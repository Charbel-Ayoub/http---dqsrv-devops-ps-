&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-FRAME 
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
&Scoped-define INTERNAL-TABLES PRODUCT POLCOM SMAALP

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW POLCOM.Product POLCOM.Policy_No POLCOM.PIN   
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW   
&Scoped-define SELF-NAME MAIN-BRW
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH PRODUCT WHERE LOOKUP(PRODUCT.Product, ~
      {&PROD-LIST}) > 0 NO-LOCK, ~
                EACH POLCOM WHERE POLCOM.Rec_Type = "1"                        AND POLCOM.PRODUCT = PRODUCT.PRODUCT NO-LOCK.       APPLY "ENTRY" TO MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY {&SELF-NAME}      FOR EACH PRODUCT WHERE LOOKUP(PRODUCT.Product, ~
      {&PROD-LIST}) > 0 NO-LOCK, ~
                EACH POLCOM WHERE POLCOM.Rec_Type = "1"                        AND POLCOM.PRODUCT = PRODUCT.PRODUCT NO-LOCK.       APPLY "ENTRY" TO MAIN-BRW.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW PRODUCT POLCOM
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW PRODUCT
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW POLCOM


/* Definitions for DIALOG-BOX Main-FRAME                                */
&Scoped-define FIELDS-IN-QUERY-Main-FRAME SMAALP.GrpProduct ~
SMAALP.GrpPolicy 
&Scoped-define OPEN-BROWSERS-IN-QUERY-Main-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}
&Scoped-define QUERY-STRING-Main-FRAME FOR EACH SMAALP SHARE-LOCK
&Scoped-define OPEN-QUERY-Main-FRAME OPEN QUERY Main-FRAME FOR EACH SMAALP SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-Main-FRAME SMAALP
&Scoped-define FIRST-TABLE-IN-QUERY-Main-FRAME SMAALP


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS CB_Prod MAIN-BRW Btn_Dump Btn_Save ~
Btn_Cancel RECT-84 
&Scoped-Define DISPLAYED-FIELDS SMAALP.GrpProduct SMAALP.GrpPolicy 
&Scoped-define DISPLAYED-TABLES SMAALP
&Scoped-define FIRST-DISPLAYED-TABLE SMAALP
&Scoped-Define DISPLAYED-OBJECTS FC_HDR CB_Prod LI_AgtPIN 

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
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_Dump 
     LABEL "Dump" 
     SIZE 15 BY 1.14.

DEFINE BUTTON Btn_Save 
     LABEL "Save" 
     SIZE 15 BY 1.14.

DEFINE VARIABLE CB_Prod AS CHARACTER FORMAT "X(256)":U 
     LABEL "Product" 
     VIEW-AS COMBO-BOX INNER-LINES 9
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 24.6 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE FC_HDR AS CHARACTER FORMAT "X(256)":U INITIAL "Bonds Selection" 
     VIEW-AS FILL-IN 
     SIZE 22.6 BY 1.05
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LI_AgtPIN AS INTEGER FORMAT ">>>>>>9":U INITIAL 0 
     LABEL "Agent PIN" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-84
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 96 BY 13.38.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      PRODUCT, 
      POLCOM SCROLLING.

DEFINE QUERY Main-FRAME FOR 
      SMAALP SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW Main-FRAME _FREEFORM
  QUERY MAIN-BRW NO-LOCK DISPLAY
      POLCOM.Product FORMAT "X(3)":U WIDTH 9
      POLCOM.Policy_No FORMAT ">>>>>>>9":U WIDTH 12
      POLCOM.PIN FORMAT ">>>>>>>9":U WIDTH 12
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 42 BY 9.52
         BGCOLOR 15 FGCOLOR 1 FONT 8 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-FRAME
     FC_HDR AT ROW 1.33 COL 40.4 COLON-ALIGNED NO-LABEL
     CB_Prod AT ROW 4.1 COL 30.6 COLON-ALIGNED
     MAIN-BRW AT ROW 6 COL 15.2
     LI_AgtPIN AT ROW 6.86 COL 73.8 COLON-ALIGNED
     SMAALP.GrpProduct AT ROW 8.24 COL 73.8 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     SMAALP.GrpPolicy AT ROW 9.67 COL 73.8 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     Btn_Dump AT ROW 17.19 COL 24.4
     Btn_Save AT ROW 17.19 COL 45.4
     Btn_Cancel AT ROW 17.19 COL 66
     RECT-84 AT ROW 3.29 COL 5.2
     SPACE(3.99) SKIP(2.37)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Bonds Selection"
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

/* SETTINGS FOR FILL-IN SMAALP.GrpPolicy IN FRAME Main-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN SMAALP.GrpProduct IN FRAME Main-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_AgtPIN IN FRAME Main-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _START_FREEFORM

OPEN QUERY {&SELF-NAME}
     FOR EACH PRODUCT WHERE LOOKUP(PRODUCT.Product,{&PROD-LIST}) > 0 NO-LOCK,
         EACH POLCOM WHERE POLCOM.Rec_Type = "1"
                       AND POLCOM.PRODUCT = PRODUCT.PRODUCT NO-LOCK.


    APPLY "ENTRY" TO MAIN-BRW.
     _END_FREEFORM
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _Where[1]         = "POLCOM.Rec_Type = ""1""
 AND POLCOM.Product = ""KSA"""
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Main-FRAME
/* Query rebuild information for DIALOG-BOX Main-FRAME
     _TblList          = "ims.SMAALP"
     _Options          = "SHARE-LOCK"
     _Query            is OPENED
*/  /* DIALOG-BOX Main-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-FRAME Main-FRAME
ON END-ERROR OF FRAME Main-FRAME /* Bonds Selection */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-FRAME Main-FRAME
ON GO OF FRAME Main-FRAME /* Bonds Selection */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-FRAME Main-FRAME
ON WINDOW-CLOSE OF FRAME Main-FRAME /* Bonds Selection */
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


&Scoped-define SELF-NAME Btn_Dump
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Dump Main-FRAME
ON CHOOSE OF Btn_Dump IN FRAME Main-FRAME /* Dump */
DO:
  RUN DumpToFile(FALSE).   

  RETURN "".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Save Main-FRAME
ON CHOOSE OF Btn_Save IN FRAME Main-FRAME /* Save */
DO:
    MESSAGE "Sure you want to Save the changes ?"
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm Action"
    UPDATE LL_WORK.

    IF LL_WORK = NO THEN RETURN "".

    RUN DumpToFile(TRUE).
    RETURN "".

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


&Scoped-define SELF-NAME SMAALP.GrpPolicy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SMAALP.GrpPolicy Main-FRAME
ON LEAVE OF SMAALP.GrpPolicy IN FRAME Main-FRAME /* Policy */
DO:
  /*  ASSIGN {&SELF-NAME}.  */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SMAALP.GrpProduct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SMAALP.GrpProduct Main-FRAME
ON LEAVE OF SMAALP.GrpProduct IN FRAME Main-FRAME /* Product */
DO:
    ASSIGN {&SELF-NAME}:SCREEN-VALUE = CAPS({&SELF-NAME}:SCREEN-VALUE).
           /*{&SELF-NAME}.   */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-FRAME
ON ENTRY OF MAIN-BRW IN FRAME Main-FRAME
DO:  
    RUN ON-VCH-BRW.            
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME Main-FRAME
DO:
    RUN ON-VCH-BRW.        
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DumpToFile Main-FRAME 
PROCEDURE DumpToFile :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER LL_SAVE AS LOG NO-UNDO.
DEF VAR LI_AGENTPIN         AS INT  NO-UNDO.
DEF VAR LC_GrpProd          AS CHAR NO-UNDO.
DEF VAR LI_GrpPol           AS INT  NO-UNDO.
DEF BUFFER B-POLCOM FOR POLCOM.

DO WITH FRAME MAIN-FRAME:
    ASSIGN LC_IMP_D = DirName + "\BOND" + CB_PROD 
                              + STRING(DAY(TODAY),"99")
                              + STRING(MONTH(TODAY),"99") 
                              + STRING(YEAR(TODAY),"9999")     
                              + ".TXT".

    OUTPUT STREAM T-STREAM TO VALUE(LC_IMP_D).

    EXPORT STREAM T-STREAM DELIMITER ","
                    "Product"
                    "Policy"
                    "Holder PIN"
                    "Agent PIN"
                    "GrpProduct"  
                    "GrpPolicy".                    

    GET FIRST MAIN-BRW NO-LOCK.
    DO WHILE AVAILABLE POLCOM:     
        RUN ON-VCH-BRW.
        ASSIGN LC_GrpProd  = SMAALP.GrpProduct:SCREEN-VALUE
               LI_GrpPol   = INT(SMAALP.GrpPolicy:SCREEN-VALUE)
               LI_AGENTPIN = INT(LI_AgtPIN:SCREEN-VALUE).
        IF LL_SAVE THEN DO:
            FIND SMAALP WHERE SMAALP.POL_SERNO = POLCOM.POL_SERNO EXCLUSIVE-LOCK NO-ERROR.
            IF AVAIL SMAALP THEN DO:                        
               ASSIGN SMAALP.GrpProduct = LC_GrpProd
                      SMAALP.GrpPolicy  = LI_GrpPol.
            END.
        END.
        
        EXPORT STREAM T-Stream DELIMITER ","
            POLCOM.Product
            POLCOM.Policy_No
            POLCOM.PIN
            LI_AGENTPIN
            LC_GrpProd
            LI_GrpPol.

        GET NEXT MAIN-BRW NO-LOCK.
    END.

        
    OUTPUT STREAM T-STREAM CLOSE.    
    MESSAGE "Dump File was created under " + LC_IMP_D.
END.

RETURN "".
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

  {&OPEN-QUERY-Main-FRAME}
  GET FIRST Main-FRAME.
  DISPLAY FC_HDR CB_Prod LI_AgtPIN 
      WITH FRAME Main-FRAME.
  IF AVAILABLE SMAALP THEN 
    DISPLAY SMAALP.GrpProduct SMAALP.GrpPolicy 
      WITH FRAME Main-FRAME.
  ENABLE CB_Prod MAIN-BRW Btn_Dump Btn_Save Btn_Cancel RECT-84 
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
    RUN FILL_Combo.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ON-VCH-BRW Main-FRAME 
PROCEDURE ON-VCH-BRW :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER B-POLCOM FOR POLCOM.
DEF VAR LI_AGTALT AS INT NO-UNDO.
DEF VAR LC_AGTLST AS CHAR NO-UNDO.
DEF VAR LC_AGTALT AS CHAR NO-UNDO.

ASSIGN LC_AGTLST = "256044,244271,438642,443709,544712"  /*O*/
       LC_AGTALT = "136253,244263,441943,442032,292833". /*I*/
ASSIGN LC_AGTLST = ""  /*O*/
       LC_AGTALT = "". /*I*/

DO WITH FRAME MAIN-FRAME:
    IF AVAIL POLCOM THEN DO:        
        ASSIGN SMAALP.GrpProduct:SCREEN-VALUE = ""
               SMAALP.GrpPolicy:SCREEN-VALUE  = "0".
        FIND SMAALP WHERE SMAALP.POL_SERNO = POLCOM.POL_SERNO EXCLUSIVE-LOCK NO-ERROR.
        IF AVAIL SMAALP THEN DO:            
            ASSIGN SMAALP.GrpProduct:SCREEN-VALUE = SMAALP.GrpProduct
                   SMAALP.GrpPolicy:SCREEN-VALUE  = STRING(SMAALP.GrpPolicy).
            FIND AGENTS WHERE AGENTS.Agt_Code = POLCOM.Agt_Code NO-LOCK NO-ERROR.
            IF AVAIL AGENTS THEN DO:
                ASSIGN LI_AgtPIN:SCREEN-VALUE = STRING(AGENTS.PIN)
                       LI_AgtPIN = AGENTS.PIN
                       LI_AGTALT = LI_AgtPIN.
                IF LOOKUP(STRING(AGENTS.PIN),LC_AGTLST) > 0 THEN DO:
                   ASSIGN LI_AGTALT = INT(ENTRY(LOOKUP(STRING(AGENTS.PIN),LC_AGTLST),LC_AGTALT)).
                END.
                IF LI_AgtPIN = POLCOM.PIN THEN DO:
                    /*Agnet & Policy Holder is the same*/
                    ASSIGN SMAALP.GrpProduct:SENSITIVE = NO
                           SMAALP.GrpPolicy:SENSITIVE  = NO.
                END.
                ELSE DO:                    
                    IF (SMAALP.GrpProduct = "" OR SMAALP.GrpPolicy = 0) THEN DO:
                        FIND FIRST B-POLCOM WHERE B-POLCOM.PIN      = LI_AgtPIN
                                              AND B-POLCOM.Rec_Type = "1" 
                                              AND LOOKUP(B-POLCOM.Product,{&PROD-LIST}) > 0 NO-LOCK NO-ERROR.
                        IF NOT AVAIL B-POLCOM AND LI_AGTALT <> LI_AgtPIN THEN DO:
                           FIND FIRST B-POLCOM WHERE B-POLCOM.PIN      = LI_AGTALT
                                                 AND B-POLCOM.Rec_Type = "1" 
                                                 AND LOOKUP(B-POLCOM.Product,{&PROD-LIST}) > 0 NO-LOCK NO-ERROR.
                        END.
                        IF AVAIL B-POLCOM THEN DO:
                            ASSIGN SMAALP.GrpProduct:SCREEN-VALUE = B-POLCOM.Product
                                   SMAALP.GrpPolicy:SCREEN-VALUE  = STRING(B-POLCOM.Policy_No).
                        END.
                    END.                    
                    ASSIGN SMAALP.GrpProduct:SENSITIVE = NO
                           SMAALP.GrpPolicy:SENSITIVE  = NO.
                END.
            END.
            ELSE DO:
                MESSAGE "AGENTS record not found.".
            END.
        END.
        ELSE DO:
            MESSAGE "SMAALP record not found.".
        END.
    END.
END.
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
            FOR EACH PRODUCT WHERE LOOKUP(PRODUCT.Product,{&PROD-LIST}) > 0 NO-LOCK,
                EACH POLCOM WHERE POLCOM.Rec_Type = "1"
                              AND POLCOM.PRODUCT = PRODUCT.PRODUCT NO-LOCK.
    END.
    ELSE DO:
        OPEN QUERY MAIN-BRW 
             FOR EACH PRODUCT WHERE PRODUCT.Product = LCB_PROD NO-LOCK,
                 EACH POLCOM WHERE POLCOM.Rec_Type = "1"
                               AND POLCOM.PRODUCT = PRODUCT.PRODUCT NO-LOCK.
    END.
END.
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
/*
DO WITH FRAME MAIN-FRAME:    
    /*Add the case of the grpproduct and grppolicy are both empty*/
    IF POLCOM.Product   = SMAALP.GrpProduct:SCREEN-VALUE  AND 
       POLCOM.Policy_No = INTEGER(SMAALP.GrpPolicy:SCREEN-VALUE) THEN DO:
        MESSAGE "Could not be the same policy".
        RETURN "ERROR".
    END.
    FIND PRODUCT WHERE PRODUCT.Product = SMAALP.GrpProduct:SCREEN-VALUE NO-LOCK NO-ERROR.
    IF AVAILABLE PRODUCT THEN DO:
        DEF BUFFER B-POLCOM FOR POLCOM.
        
        FIND B-POLCOM WHERE B-POLCOM.Rec_Type  = "1"
                        AND B-POLCOM.Product   = SMAALP.GrpProduct:SCREEN-VALUE
                        AND B-POLCOM.Policy_No = INTEGER(SMAALP.GrpPolicy:SCREEN-VALUE) NO-LOCK NO-ERROR.
        IF AVAILABLE B-POLCOM THEN DO:
            IF B-POLCOM.STATUS_CODE = "I" THEN DO:
                RUN INSUR\PROD\ALPGETSTR.P (B-POLCOM.PRODUCT,B-POLCOM.STR_NO,"PrefixCode",B-POLCOM.CUR_CODE,OUTPUT LC_Work).        
                IF TRIM(LC_Work) <> {&SAFIR_PLAN} THEN DO:
                    MESSAGE "Invalid Product Type ".
                    RETURN "ERROR".
                END.
            END.
            ELSE DO:
                MESSAGE "Policy should be Inforce [BOND].".
                RETURN "ERROR".
            END.
        END.
        ELSE DO:     
            MESSAGE "Policy does not exists [BOND].".
            RETURN "ERROR".
        END.
    END.
    ELSE DO:     
        MESSAGE "Product does not exist. [BOND]".
        RETURN "ERROR".
    END.    
END.
*/
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

