&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-CODES FOR ims.CODES.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: util\SysParam.w
  Description: System Parameters (_SYSTEM.INI) in Treeview
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */

DEF VAR hSelected AS INT NO-UNDO.
DEF VAR hNode AS INT NO-UNDO.
DEF VAR hNodeNo AS INT NO-UNDO.

DEF VAR LC_Work AS CHAR NO-UNDO.
DEF VAR LI_Work AS INT NO-UNDO.
DEF VAR LD_Work AS DEC NO-UNDO.
DEF VAR LL_Work AS LOG NO-UNDO.
DEF VAR LD_Date AS DATE NO-UNDO.
DEF VAR LC_Action AS CHAR NO-UNDO.
DEF VAR LL_Edit AS LOG NO-UNDO.
DEF VAR nNbrParam AS INT NO-UNDO.

DEF VAR cCode AS CHAR NO-UNDO.
DEF VAR cType AS CHAR NO-UNDO.
DEF VAR cVal AS CHAR NO-UNDO.
DEF VAR cFormat AS CHAR NO-UNDO.
DEF VAR cItem AS CHAR NO-UNDO.
DEF VAR cItemValue AS CHAR NO-UNDO.
DEF VAR cCodes AS CHAR NO-UNDO.
DEF VAR cValues AS CHAR NO-UNDO.
DEF VAR A AS CHAR NO-UNDO.
DEF VAR iNode AS INT NO-UNDO.
DEF VAR j AS INT NO-UNDO.
DEF VAR cEntry AS CHAR NO-UNDO.
DEF VAR cDesc AS CHAR NO-UNDO.


DEF VAR cTab AS CHAR INIT "~t" NO-UNDO.
DEF VAR cSavedNodeInfo AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Bn_Close cHelp 
&Scoped-Define DISPLAYED-OBJECTS cNbrParam cCopyright 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of handles for OCX Containers                            */
DEFINE VARIABLE CtrlFrame AS WIDGET-HANDLE NO-UNDO.
DEFINE VARIABLE chCtrlFrame AS COMPONENT-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Close 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Close" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Bn_CYTable 
     LABEL "Update Table..." 
     SIZE 19.4 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Reports 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Reports" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE cHelp AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 91 BY 4
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE cCopyright AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 42.2 BY .62
     FONT 4 NO-UNDO.

DEFINE VARIABLE cNbrParam AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 36.8 BY .62
     FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 94 BY 19.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     Bn_Reports AT ROW 1.1 COL 83.8
     Bn_Close AT ROW 1.1 COL 89.8
     Bn_CYTable AT ROW 1.14 COL 61.8
     cHelp AT ROW 17.19 COL 3.2 NO-LABEL
     cNbrParam AT ROW 21.62 COL 1.2 COLON-ALIGNED NO-LABEL
     cCopyright AT ROW 21.62 COL 51.6 COLON-ALIGNED NO-LABEL
     RECT-2 AT ROW 2.52 COL 1.8
     " Insurance Management System" VIEW-AS TEXT
          SIZE 31.6 BY .62 AT ROW 2.19 COL 3.2
          FONT 4
     SPACE(61.39) SKIP(19.47)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "System Parameters".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-CODES B "?" ? ims CODES
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Bn_CYTable IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Reports IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cCopyright IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR EDITOR cHelp IN FRAME MAIN-FRAME
   NO-DISPLAY                                                           */
ASSIGN 
       cHelp:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       cHelp:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN cNbrParam IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

 


/* **********************  Create OCX Containers  ********************** */

&ANALYZE-SUSPEND _CREATE-DYNAMIC

&IF "{&OPSYS}" = "WIN32":U AND "{&WINDOW-SYSTEM}" NE "TTY":U &THEN

CREATE CONTROL-FRAME CtrlFrame ASSIGN
       FRAME           = FRAME MAIN-FRAME:HANDLE
       ROW             = 3
       COLUMN          = 3.2
       HEIGHT          = 13.95
       WIDTH           = 91
       HIDDEN          = no
       SENSITIVE       = yes.
      CtrlFrame:NAME = "CtrlFrame":U .
/* CtrlFrame OCXINFO:CREATE-CONTROL from: {6C00BE45-F188-11D2-8CE6-00A0D21A0A6B} type: TreeView4GL */
      CtrlFrame:MOVE-AFTER(Bn_CYTable:HANDLE IN FRAME MAIN-FRAME).

&ENDIF

&ANALYZE-RESUME /* End of _CREATE-DYNAMIC */


/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* System Parameters */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* System Parameters */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_CYTable
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_CYTable MAIN-FRAME
ON CHOOSE OF Bn_CYTable IN FRAME MAIN-FRAME /* Update Table... */
DO:
   ASSIGN hNodeNo = hSelected
          LI_Work = NUM-ENTRIES(ENTRY(1,ENTRY(2, CODES.Eng_Full, "="),"|"))
          LL_Work = chCtrlFrame:TreeView4GL:Expanded(hNode).
   IF LC_Action <> "View" THEN DO:
      chCtrlFrame:TreeView4GL:Expanded(hNode) = false.
      FIND B-CODES WHERE RECID(B-CODES) = RECID(CODES) NO-LOCK NO-ERROR.
      IF NOT AVAILABLE B-CODES THEN RETURN.
      FIND CODES WHERE RECID(CODES) = RECID(B-CODES) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE CODES THEN RETURN.
   END.
   RUN util\CYTable.w (BUFFER CODES, LC_Action, ENTRY(1,CODES.Eng_Full,"="), cFormat).   
   IF LC_Action <> "View" THEN DO:
      FIND CODES WHERE RECID(CODES) = RECID(B-CODES) NO-LOCK NO-ERROR.
      j = NUM-ENTRIES(ENTRY(1,ENTRY(2, CODES.Eng_Full, "="),"|")).
      IF j <> LI_Work THEN DO:
         chCtrlFrame:TreeView4GL:clear().
         chCtrlFrame:TreeView4GL:TreeRefresh = false.
         RUN SetFrame.
         chCtrlFrame:TreeView4GL:TreeRefresh = True.
         chCtrlFrame:TreeView4GL:GoToNode(hNodeNo).
         chCtrlFrame:TreeView4GL:Expanded(hNode) = LL_Work.
      END.
      APPLY "ENTRY" TO CtrlFrame.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CtrlFrame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CtrlFrame MAIN-FRAME OCX.OnChange
PROCEDURE CtrlFrame.TreeView4GL.OnChange .
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  Required for OCX.
    NodeInfo
  Notes:       
------------------------------------------------------------------------------*/
DEFINE INPUT PARAMETER p-NodeInfo AS CHARACTER NO-UNDO.
DEF VAR cCurDesc AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN cSavedNodeInfo = p-NodeInfo
          hSelected = INTEGER(ENTRY(1,p-NodeInfo,chr(1)))
          hNode = INTEGER(ENTRY(2,p-NodeInfo,chr(1)))
          LC_Work = entry(6,entry(3,p-nodeinfo,chr(1)), "~t")
          cCode = entry(1,LC_Work,"|")
          cType = entry(2,LC_Work,"|")
          cItem = entry(3,LC_Work,"|")
          cItemValue = entry(4,LC_Work,"|").
      
   FIND CODES WHERE CODES.Tbl_Name = "_SYSTEM.INI"
                AND CODES.Code = cCode NO-LOCK NO-ERROR.
   IF AVAILABLE CODES THEN DO:
      ASSIGN cHelp = CODES.Arb_Full
             cFormat = CODES.Arb_Short
             cType = CODES.Eng_Short
             cVal  = ENTRY(2,CODES.Eng_Full,"=").
      IF cHelp <> "" THEN
         DISPLAY cHelp WITH FRAME MAIN-FRAME.
      ELSE 
         HIDE cHelp IN FRAME MAIN-FRAME.
      IF cType = "Cyt" THEN DO:
         IF cItem = "" AND
            LL_Edit THEN
            ENABLE Bn_CYTable WITH FRAME MAIN-FRAME.
         ELSE 
            DISABLE Bn_CYTable WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         DISABLE Bn_CYTable WITH FRAME MAIN-FRAME.
      END.
      IF LOOKUP(cType,",Hdr") = 0 THEN DO:
         IF cType = "CyT" THEN DO:
            IF cItem <> "" THEN DO:
               ASSIGN LC_Work = ENTRY(2,CODES.Eng_Full,"=")
                      LI_Work = LOOKUP(cItem, ENTRY(1,LC_Work,"|")).
               IF LI_Work > 0 THEN DO:
                  cVal = ENTRY(LI_Work,ENTRY(2,LC_Work,"|")).
                  IF CODES.Arb_Short <> "" THEN DO:
                     cVal = TRIM(STRING(DECIMAL(cVal), CODES.Arb_Short)).
                  END.
                  LC_Work = entry(3,p-nodeinfo,chr(1)).
                  cCurDesc = ENTRY(1, ENTRY(2,LC_Work,"~t"), "=").
                  ENTRY(2,LC_Work,"~t") = cCurDesc + " = " + cVal.
                  chCtrlFrame:TreeView4GL:ChangeNode(hSelected, LC_Work).
               END.
            END.
         END.
         ELSE DO:
            IF CODES.Arb_Short = "" THEN DO:
               cVal = ENTRY(2,CODES.Eng_Full,"=").
            END.
            ELSE DO:
               CASE CODES.Eng_Short:
                    WHEN "Int" OR
                    WHEN "Dec" THEN cVal = TRIM(STRING(DECIMAL(ENTRY(2,CODES.Eng_Full,"=")),CODES.Arb_Short)).
                    WHEN "Dat" THEN cVal = (IF ENTRY(2,CODES.Eng_Full,"=") = ""
                                               THEN ""
                                               ELSE TRIM(STRING(DATE(ENTRY(2,CODES.Eng_Full,"=")),CODES.Arb_Short))).
                    OTHERWISE       cVal = TRIM(STRING(ENTRY(2,CODES.Eng_Full,"="),CODES.Arb_Short)).
               END CASE.
               /*IF CODES.Eng_Short = "Int" OR
                  CODES.Eng_Short = "Dec" THEN DO:
                  cVal = TRIM(STRING(DECIMAL(ENTRY(2,CODES.Eng_Full,"=")),CODES.Arb_Short)).
               END.
               ELSE DO:
                  cVal = TRIM(STRING(DATE(ENTRY(2,CODES.Eng_Full,"=")),CODES.Arb_Short)).
               END.*/
            END.
            LC_Work = entry(3,p-nodeinfo,chr(1)).
            ENTRY(2,LC_Work,"~t") = ENTRY(1,CODES.Eng_Full,"=") + " = " + cVal.
            chCtrlFrame:TreeView4GL:ChangeNode(hSelected, LC_Work).
         END.
      END.
   END.
   ELSE DO:
      cHelp:VISIBLE = no.
   END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CtrlFrame MAIN-FRAME OCX.OnDblClick
PROCEDURE CtrlFrame.TreeView4GL.OnDblClick .
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  None required for OCX.
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF NOT LL_Edit THEN RETURN.
   IF LOOKUP(cType,",Hdr") > 0 THEN RETURN.
   IF cType = "CyT" AND
      cItem = "" THEN RETURN.
   IF (CODES.Protected AND NOT GL_Admin) THEN RETURN.
   RUN UpdateNode.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CtrlFrame MAIN-FRAME OCX.OnKeyPress
PROCEDURE CtrlFrame.TreeView4GL.OnKeyPress .
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  Required for OCX.
    Key
  Notes:       
------------------------------------------------------------------------------*/

DEFINE INPUT-OUTPUT PARAMETER p-Key AS INTEGER NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   IF p-Key = 13 THEN DO:
      IF LOOKUP(cType,",Hdr") > 0 THEN DO:
         chCtrlFrame:TreeView4GL:Expanded(hNode) = 
            NOT chCtrlFrame:TreeView4GL:Expanded(hNode).
         RETURN.
      END.
      IF cType = "CyT" AND
         cItem = "" THEN DO:
         chCtrlFrame:TreeView4GL:Expanded(hNode) = 
            NOT chCtrlFrame:TreeView4GL:Expanded(hNode).
         RETURN.
      END.
      IF LL_Edit THEN DO:
         IF (CODES.Protected AND NOT GL_Admin) THEN RETURN.
         RUN UpdateNode.
      END.
   END.
   ELSE DO:
      RETURN NO-APPLY.
   END.
END.
RETURN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
RUN lib\CanDoIt.p ("SYSINI", "View", OUTPUT LL_Work).
IF NOT LL_Work THEN DO:
   MESSAGE "Sorry, but you are Not Allowed to RUn this Process!" SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
   RETURN "ERROR".
END.
/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN lib\CanDoIt.p ("SYSINI", "Edit", OUTPUT LL_Edit).
   ASSIGN LC_Action = (IF LL_Edit THEN "Edit" ELSE "View")
          cCopyright = " " + chr(169) + " 1998, Data Quest sal. All rights reserved.".
   RUN enable_UI.
   RUN SetFrame.
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   cNbrParam = TRIM(STRING(nNbrParam,">>>,>>9")) + " Parameters are Defined.".
   DISPLAY cNbrParam WITH FRAME MAIN-FRAME.
   RUN lib\CanDoIt.p ("SYSINI", "Reports", OUTPUT LL_Work).
   ASSIGN Bn_Reports:SENSITIVE = LL_Work
          Bn_CYTable:VISIBLE = LL_Edit.
   chCtrlFrame:TreeView4GL:GoToNode( 0 ).
   LC_Work = chCtrlFrame:TreeView4GL:GetSelectedNode().
   hNode = INTEGER(ENTRY(2,LC_Work,chr(1))).
   chCtrlFrame:TreeView4GL:Expanded(hNode) = True.
   WAIT-FOR CHOOSE OF Bn_Close.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE control_load MAIN-FRAME  _CONTROL-LOAD
PROCEDURE control_load :
/*------------------------------------------------------------------------------
  Purpose:     Load the OCXs    
  Parameters:  <none>
  Notes:       Here we load, initialize and make visible the 
               OCXs in the interface.                        
------------------------------------------------------------------------------*/

&IF "{&OPSYS}" = "WIN32":U AND "{&WINDOW-SYSTEM}" NE "TTY":U &THEN
DEFINE VARIABLE UIB_S    AS LOGICAL    NO-UNDO.
DEFINE VARIABLE OCXFile  AS CHARACTER  NO-UNDO.

OCXFile = SEARCH( "SysParam.wrx":U ).
IF OCXFile = ? THEN
  OCXFile = SEARCH(SUBSTRING(THIS-PROCEDURE:FILE-NAME, 1,
                     R-INDEX(THIS-PROCEDURE:FILE-NAME, ".":U), "CHARACTER":U) + "wrx":U).

IF OCXFile <> ? THEN
DO:
  ASSIGN
    chCtrlFrame = CtrlFrame:COM-HANDLE
    UIB_S = chCtrlFrame:LoadControls( OCXFile, "CtrlFrame":U)
  .
  RUN initialize-controls IN THIS-PROCEDURE NO-ERROR.
END.
ELSE MESSAGE "SysParam.wrx":U SKIP(1)
             "The binary control file could not be found. The controls cannot be loaded."
             VIEW-AS ALERT-BOX TITLE "Controls Not Loaded".

&ENDIF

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
  RUN control_load.
  DISPLAY cNbrParam cCopyright 
      WITH FRAME MAIN-FRAME.
  ENABLE Bn_Close cHelp 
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
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN A = "0" + cTab + "System Parameters" + cTab + "18~t~t~t" + "|Hdr||"
          iNode = 0.
   chCtrlFrame:TreeView4GL:addnodes( A ).
   chCtrlFrame:TreeView4GL:TreeRefresh = false.
   FOR EACH CODES WHERE CODES.Tbl_Name = "_SYSTEM.INI"
                    AND (CODES.Code_Status = TRUE OR GL_Develop) NO-LOCK
         BY CODES.Repl_With:
       IF CODES.Code BEGINS "_---" THEN DO:
          ASSIGN A = "0" + cTab + "Installation Parameters" + cTab + "18~t~t~t" + "|Hdr||"
                 iNode = 0.
          chCtrlFrame:TreeView4GL:addnodes( A ).
          NEXT.
       END.
       IF CODES.Eng_Short = "Hdr" THEN DO:
          ASSIGN A = "1" + cTab + ENTRY(1, CODES.Eng_Full,"=") + cTab + "2~t~t~t" + CODES.Code + "|Hdr||"
                 iNode = 1.
          chCtrlFrame:TreeView4GL:addnodes( A ).
          NEXT.
       END.

       RUN SetSimpleNode.
       chCtrlFrame:TreeView4GL:addnodes( A ).
       IF CODES.Eng_Short = "CyT" THEN DO:
          ASSIGN LC_Work = ENTRY(2,CODES.Eng_Full,"=")
                 cCodes  = ENTRY(1,LC_Work,"|")
                 cValues = ENTRY(2,LC_Work,"|")
                 LI_Work = NUM-ENTRIES(cCodes)
                 cFormat = CODES.Arb_Short.
          DO j = 1 TO LI_Work:
             cEntry = ENTRY(j,cCodes).
             RUN SetTableNode.
             chCtrlFrame:TreeView4GL:addnodes( A ).
          END.
       END.
   END.
   nNbrParam = chCtrlFrame:TreeView4GL:ChildrenNumber(0).
   chCtrlFrame:TreeView4GL:TreeRefresh = true.
   APPLY "ENTRY" TO CtrlFrame.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetSimpleNode MAIN-FRAME 
PROCEDURE SetSimpleNode :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF CODES.Arb_Short = "" OR
      CODES.Eng_Short = "Dat" THEN DO:
      cVal = ENTRY(2,CODES.Eng_Full,"=").
   END.
   ELSE DO:
       IF CODES.Eng_Short = "Int" OR
          CODES.Eng_Short = "Dec" THEN DO:
          cVal = TRIM(STRING(DECIMAL(ENTRY(2,CODES.Eng_Full,"=")),CODES.Arb_Short)).
       END.
       ELSE DO:
          cVal = TRIM(STRING(ENTRY(2,CODES.Eng_Full,"="),CODES.Arb_Short)).
       END.
   END.
   A = TRIM(STRING(iNode + 1)) + cTab +
       ENTRY(1,CODES.Eng_Full,"=") + " = " +
       (IF CODES.Eng_Short = "CyT" 
           THEN "[ ... ]" 
           ELSE cVal) + cTab +
       "0~t1~t~t" + CODES.Code + "|" + CODES.Eng_Short + "|" +
       (IF CODES.Eng_Short = "CyT" THEN "" ELSE ENTRY(1,CODES.Eng_Full,"=")) + "|" +
       (IF CODES.Eng_Short = "CyT" THEN "" ELSE ENTRY(2,CODES.Eng_Full,"=")).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetTableNode MAIN-FRAME 
PROCEDURE SetTableNode :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND CURRENCY WHERE CURRENCY.Cur_Code = cEntry NO-LOCK NO-ERROR.
   ASSIGN cDesc = (IF NOT AVAILABLE CURRENCY
                      THEN ("C/Y: " + cEntry + " Not Found!")
                      ELSE (cEntry + " - " + CURRENCY.Cur_Desc + " (" + CURRENCY.Cur_Short + ")"))
          cVal  = (IF cFormat  = ""
                      THEN TRIM(STRING(DECIMAL(ENTRY(j,cValues))))
                      ELSE TRIM(STRING(DECIMAL(ENTRY(j,cValues)),cFormat)))
          A = "3" + cTab + 
              cDesc + " = " + cVal + cTab +
              "17~t17~t~t" +
              CODES.Code + "|" + CODES.Eng_Short + "|" +
              cEntry + "|" + cVal.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateNode MAIN-FRAME 
PROCEDURE UpdateNode :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR i as int no-undo.

DO WITH FRAME MAIN-FRAME:
   CASE cType:
        WHEN "Int" THEN DO:
             LI_Work = INTEGER(cItemValue).
             RUN util\InpInt.w (cItem, "System Parameter: " + cItem, 
                                (IF cFormat = ""
                                    THEN ">>>,>>>,>>9"
                                    ELSE cFormat),
                                cHelp,
                                INPUT-OUTPUT LI_Work).
            cItemValue = TRIM(STRING(LI_Work)).
         END.
        WHEN "Dec" THEN DO:
             LD_Work = DECIMAL(cItemValue).
             RUN util\InpDec.w (cItem, "System Parameter: " + cItem, 
                                (IF cFormat = ""
                                    THEN ">>>,>>>,>>9.99<"
                                    ELSE cFormat),
                                cHelp,
                                INPUT-OUTPUT LD_Work).
            cItemValue = TRIM(STRING(LD_Work)).
         END.
        WHEN "Dat" THEN DO:
             LD_Date = (IF cItemValue = "" THEN ? ELSE DATE(cItemValue)).
             RUN util\InpDate.w (cItem, "System Parameter: " + cItem, 
                                 "99/99/9999",
                                cHelp,
                                INPUT-OUTPUT LD_Date).
            IF LD_Date <> ? THEN DO:
               cItemValue = STRING(LD_Date,"99/99/9999").
            END.
            ELSE DO:
               cItemValue ="".
            END.
         END.
        WHEN "Chr" THEN DO:
             ASSIGN LC_Work = cItemValue
                    LL_Work = no.
             RUN util\InpChar.w (cItem, "System Parameter: " + cItem, 
                                (IF cFormat = ""
                                    THEN "X(50)"
                                    ELSE cFormat),
                                cHelp,
                                INPUT-OUTPUT LC_Work,
                                INPUT-OUTPUT LL_Work).
            IF NOT LL_Work THEN
              cItemValue = LC_Work.
         END.
        WHEN "Log" THEN DO:
             LL_Work = (cItemValue = "yes").
             RUN util\InpLog.w (cItem, "System Parameter: " + cItem, 
                                (IF cFormat = ""
                                    THEN "yes/no"
                                    ELSE cFormat),
                                cHelp,
                                INPUT-OUTPUT LL_Work).
            
            IF LL_Work <> ? THEN
               cItemValue = STRING(LL_Work, "yes/no").
         END.
        WHEN "CyT" THEN DO:
             FIND CURRENCY WHERE CURRENCY.Cur_Code = cItem NO-LOCK NO-ERROR.
             ASSIGN LC_Work = (IF AVAILABLE CURRENCY THEN CURRENCY.Cur_Desc ELSE "C/Y: " + cItem + " Not Found!")
                    LD_Work = DECIMAL(cItemValue).
             RUN util\InpDec.w (LC_Work, "System Parameter for Currency: " + cItem, 
                                (IF cFormat = ""
                                    THEN ">>>,>>>,>>9.99<"
                                    ELSE cFormat),
                                cHelp,
                                INPUT-OUTPUT LD_Work).
            cItemValue = TRIM(STRING(LD_Work)).
         END.
   END CASE.
   FIND B-CODES WHERE RECID(B-CODES) = RECID(CODES) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE B-CODES THEN DO:
      IF cType <> "CyT" THEN DO:
         B-CODES.Eng_Full = ENTRY(1,B-CODES.Eng_Full,"=") + "=" + cItemValue.
         FIND B-CODES WHERE RECID(B-CODES) = RECID(CODES) NO-LOCK NO-ERROR.
         RUN SetSimpleNode.
         chCtrlFrame:TreeView4GL:ChangeNode(hSelected, A).
      END.
      ELSE DO:
         ASSIGN LC_Work = ENTRY(2,B-CODES.Eng_Full,"=")
                cCodes  = ENTRY(1,LC_Work,"|")
                cValues = ENTRY(2,LC_Work,"|")
                i = LOOKUP(cItem, cCodes).
         IF i > 0 THEN DO:
            ASSIGN ENTRY(i,cValues) = cItemValue
                   B-CODES.Eng_Full = ENTRY(1,B-CODES.Eng_Full,"=") + "=" + 
                                      (cCodes + "|" + cValues).
            FIND B-CODES WHERE RECID(B-CODES) = RECID(CODES) NO-LOCK NO-ERROR.
            ASSIGN LC_Work = ENTRY(2,CODES.Eng_Full,"=")
                   cCodes  = ENTRY(1,LC_Work,"|")
                   cValues = ENTRY(2,LC_Work,"|")
                   cEntry = cItem
                   j = LOOKUP(cItem, cCodes).
            IF j > 0 THEN DO:
               RUN SetTableNode.
               chCtrlFrame:TreeView4GL:ChangeNode(hSelected, A).
            END.
         END.
      END.
   END.
   ELSE DO:
      MESSAGE "System Parameter is being Changed" SKIP
              "by Another User, Please Try Later!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.
   APPLY "ENTRY" TO CtrlFrame.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

