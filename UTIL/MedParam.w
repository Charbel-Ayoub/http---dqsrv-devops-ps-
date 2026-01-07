&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-CODES FOR ims.CODES.
DEFINE BUFFER S-CODES FOR ims.CODES.
DEFINE BUFFER V-CODES FOR ims.CODES.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: util\MedParam.w
  Description: Medical Parameters (_MED-TTY.INI) in Treeview
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}

/* Parameters Definitions ---                                           */
/*
DEF INPUT PARAMETER iSerialNo AS INT NO-UNDO.
*/
DEF VAR iSerialNo AS INT INIT 1 NO-UNDO.

DEF VAR cSerialNo AS CHAR NO-UNDO.
DEF VAR cTable AS CHAR NO-UNDO.
DEF VAR cCodeType AS CHAR NO-UNDO.
DEF VAR cCodesTable AS CHAR NO-UNDO.
DEF VAR cHeader AS CHAR NO-UNDO.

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
DEF VAR iSelectedLevel AS INT NO-UNDO.
DEF VAR cSelectedLabel AS CHAR NO-UNDO.
DEF VAR lSelectedhasChildren AS LOG NO-UNDO.
DEF VAR cParents AS CHAR EXTENT 30 NO-UNDO.

DEF STREAM R-STREAM.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Bn_Close cHelp Bn_Help 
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
DEFINE BUTTON Bn_Add 
     IMAGE-UP FILE "icons/new_u.bmp":U
     IMAGE-DOWN FILE "icons/new_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/new_h.bmp":U
     LABEL "Add" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Bn_Close 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Close" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Bn_CYTable 
     IMAGE-UP FILE "icons/apptl.ico":U
     IMAGE-DOWN FILE "icons/grid.bmp":U
     IMAGE-INSENSITIVE FILE "icons/appts.ico":U NO-FOCUS FLAT-BUTTON
     LABEL "Table" 
     SIZE 6.8 BY 1.76 TOOLTIP "No Table Here"
     BGCOLOR 8 .

DEFINE BUTTON Bn_Delete 
     IMAGE-UP FILE "icons/del_u.bmp":U
     IMAGE-DOWN FILE "icons/del_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/del_h.bmp":U
     LABEL "Delete" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Bn_Edit 
     IMAGE-UP FILE "icons/edit_u.bmp":U
     IMAGE-DOWN FILE "icons/edit_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/edit_h.bmp":U
     LABEL "Edit" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Bn_Help 
     IMAGE-UP FILE "icons/help_u.bmp":U
     IMAGE-DOWN FILE "icons/help_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/help_h.bmp":U NO-FOCUS
     LABEL "Help" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Bn_Reports 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Reports" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Bn_SetHelp 
     IMAGE-UP FILE "icons/lightblue.bmp":U
     IMAGE-DOWN FILE "icons/lightyellow.bmp":U
     IMAGE-INSENSITIVE FILE "icons/lightoff.ico":U NO-FOCUS FLAT-BUTTON
     LABEL "SetHelp" 
     SIZE 6.8 BY 1.76
     BGCOLOR 8 .

DEFINE VARIABLE cHelp AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 112.8 BY 5.38
     BGCOLOR 8 FONT 4 NO-UNDO.

DEFINE VARIABLE cCopyright AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 42.2 BY .62
     FGCOLOR 7 FONT 4 NO-UNDO.

DEFINE VARIABLE cMessage AS CHARACTER FORMAT "X(256)":U 
     LABEL "" 
      VIEW-AS TEXT 
     SIZE 43.2 BY .62
     FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE cNbrParam AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 36.8 BY .62
     FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 116.2 BY 20.33.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 116.2 BY 2.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     Bn_CYTable AT ROW 1.29 COL 83.2 NO-TAB-STOP 
     Bn_Add AT ROW 1.29 COL 2.4 NO-TAB-STOP 
     Bn_Edit AT ROW 1.29 COL 8 NO-TAB-STOP 
     Bn_Delete AT ROW 1.29 COL 13.8 NO-TAB-STOP 
     Bn_Reports AT ROW 1.29 COL 105 NO-TAB-STOP 
     Bn_Close AT ROW 1.29 COL 111
     cHelp AT ROW 17.57 COL 3.6 NO-LABEL
     Bn_Help AT ROW 1.29 COL 98.8 NO-TAB-STOP 
     Bn_SetHelp AT ROW 1.29 COL 91.2 NO-TAB-STOP 
     cMessage AT ROW 1.62 COL 18.4 COLON-ALIGNED
     cNbrParam AT ROW 23.43 COL 2.2 NO-LABEL
     cCopyright AT ROW 23.43 COL 73.8 COLON-ALIGNED NO-LABEL
     RECT-2 AT ROW 3.05 COL 1.8
     RECT-3 AT ROW 1.14 COL 1.8
     " Insurance Management System" VIEW-AS TEXT
          SIZE 31.6 BY .62 AT ROW 2.71 COL 3.2
          FGCOLOR 1 FONT 4
     SPACE(84.19) SKIP(20.85)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Medical Underwriting Parameters".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-CODES B "?" ? ims CODES
      TABLE: S-CODES B "?" ? ims CODES
      TABLE: V-CODES B "?" ? ims CODES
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

/* SETTINGS FOR BUTTON Bn_Add IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_CYTable IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Delete IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Edit IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Reports IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_SetHelp IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cCopyright IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR EDITOR cHelp IN FRAME MAIN-FRAME
   NO-DISPLAY                                                           */
ASSIGN 
       cHelp:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       cHelp:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN cMessage IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cMessage:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cNbrParam IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME MAIN-FRAME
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
       ROW             = 3.48
       COLUMN          = 3.2
       HEIGHT          = 13.95
       WIDTH           = 113.2
       HIDDEN          = no
       SENSITIVE       = yes.
      CtrlFrame:NAME = "CtrlFrame":U .
/* CtrlFrame OCXINFO:CREATE-CONTROL from: {6C00BE45-F188-11D2-8CE6-00A0D21A0A6B} type: TreeView4GL */
      CtrlFrame:MOVE-AFTER(Bn_Close:HANDLE IN FRAME MAIN-FRAME).

&ENDIF

&ANALYZE-RESUME /* End of _CREATE-DYNAMIC */


/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Medical Underwriting Parameters */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Medical Underwriting Parameters */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Add MAIN-FRAME
ON CHOOSE OF Bn_Add IN FRAME MAIN-FRAME /* Add */
DO:
   IF iSelectedLevel > 0 THEN
      RUN AddParameter.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_CYTable
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_CYTable MAIN-FRAME
ON CHOOSE OF Bn_CYTable IN FRAME MAIN-FRAME /* Table */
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
    CASE cType:
         WHEN "Tbl" THEN DO:
              RUN util\ParamTbl.w (BUFFER CODES, LC_Action, ENTRY(1,CODES.Eng_Full,"="), cFormat).
          END.
         WHEN "Ary" THEN DO:
              IF ENTRY(1,CODES.Frn_Short,"|") BEGINS "$M:" THEN DO:
                 RUN util\ParamAry2.w (BUFFER CODES, LC_Action, ENTRY(1,CODES.Eng_Full,"="), cFormat).
              END.
              ELSE DO:
                 RUN util\ParamAry.w (BUFFER CODES, LC_Action, ENTRY(1,CODES.Eng_Full,"="), cFormat).              
              END.
          END.
         WHEN "CyT" THEN DO:
              RUN util\CYTable.w.w (BUFFER CODES, LC_Action, ENTRY(1,CODES.Eng_Full,"="), cFormat).
          END.
    END CASE.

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


&Scoped-define SELF-NAME Bn_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Delete MAIN-FRAME
ON CHOOSE OF Bn_Delete IN FRAME MAIN-FRAME /* Delete */
DO:  
   IF iSelectedLevel > 0 THEN DO:
      IF lSelectedhasChildren AND
         LOOKUP(CODES.Eng_Short, "Cyt,Tbl,Ary") = 0 THEN DO:
         MESSAGE "Node has Children!" SKIP(1)
                 "Delete ALL Children then Retry." SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
      RUN DeleteParameter.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Edit MAIN-FRAME
ON CHOOSE OF Bn_Edit IN FRAME MAIN-FRAME /* Edit */
DO: 
    IF iSelectedLevel > 0 THEN DO:
        RUN SetParameters.
        IF RETURN-VALUE = "" THEN DO:
           RUN ResetTree.
        END.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Reports MAIN-FRAME
ON CHOOSE OF Bn_Reports IN FRAME MAIN-FRAME /* Reports */
DO:
   RUN PrintStructure.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_SetHelp
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_SetHelp MAIN-FRAME
ON CHOOSE OF Bn_SetHelp IN FRAME MAIN-FRAME /* SetHelp */
DO:  
   IF iSelectedLevel > 0 THEN
      RUN SetHelp.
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
DEF VAR xType AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN cSavedNodeInfo = p-NodeInfo
          hSelected = INTEGER(ENTRY(1,p-NodeInfo,chr(1)))
          hNode = INTEGER(ENTRY(2,p-NodeInfo,chr(1)))
          LC_Work = ENTRY(3, p-NodeInfo, chr(1))
          iSelectedLevel = INTEGER(ENTRY(1, LC_Work, "~t"))
          cSelectedLabel = ENTRY(2, LC_Work, "~t")
          lSelectedhasChildren = (chCtrlFrame:TreeView4GL:FirstChild(hNode) > 0)
          LC_Work = entry(6,entry(3,p-nodeinfo,chr(1)), "~t")
          cCode = entry(1,LC_Work,"|")
          cType = entry(2,LC_Work,"|")
          cItem = entry(3,LC_Work,"|")
          cItemValue = entry(4,LC_Work,"|")
          Bn_Reports:SENSITIVE = (iSelectedLevel = 0).
   
   FIND CODES WHERE CODES.Tbl_Name = cTable
                AND CODES.Code = cCode NO-LOCK NO-ERROR.
   IF AVAILABLE CODES THEN DO:
      ASSIGN cHelp = CODES.Arb_Full + 
                     (IF GL_DEVELOP 
                         THEN (CHR(10) + CHR(10) + CODES.CODE) 
                         ELSE "")
             cFormat = CODES.Arb_Short
             cType = CODES.Eng_Short
             cVal  = (IF cType <> "Hdr" 
                         THEN ENTRY(2,CODES.Eng_Full,"=")
                         ELSE "").
      IF LOOKUP(cType, "CyT,Tbl,Ary") > 0 THEN DO:
         IF cItem = "" AND
            LL_Edit THEN DO:
            ENABLE Bn_CYTable WITH FRAME MAIN-FRAME.
            Bn_CYTable:TOOLTIP = "Update Table Grill...".
         END.
         ELSE DO:
            Bn_CYTable:TOOLTIP = "No Table here".
            DISABLE Bn_CYTable WITH FRAME MAIN-FRAME.
         END.
      END.
      ELSE DO:
         DISABLE Bn_CYTable WITH FRAME MAIN-FRAME.
         Bn_CYTable:TOOLTIP = "No Table here".
      END.
      IF LOOKUP(cType,",Hdr") = 0 THEN DO:
         IF LOOKUP(cType, "CyT,Tbl,Ary") > 0 THEN DO:
            IF cItem <> "" THEN DO:
               ASSIGN LC_Work = ENTRY(2,CODES.Eng_Full,"=")
                      LI_Work = LOOKUP(cItem, ENTRY(1,LC_Work,"|"))
                      cHelp = cHelp + (IF GL_Develop 
                                          THEN ("[" + TRIM(STRING(LI_Work)) + "]")
                                          ELSE "").
               IF LI_Work > 0 THEN DO:
                  ASSIGN cVal = ENTRY(LI_Work,ENTRY(2,LC_Work,"|"))
                         xType = ENTRY(2,CODES.Frn_Short,"|").
                  IF cFormat <> "" THEN DO:
                     IF LOOKUP(xType,"Int,Dec") > 0 THEN DO:
                        cVal = TRIM(STRING(DECIMAL(cVal), cFormat)).
                     END.
                  END.
                  LC_Work = entry(3,p-nodeinfo,chr(1)).
                  cCurDesc = ENTRY(1, ENTRY(2,LC_Work,"~t"), "=").
                  ENTRY(2,LC_Work,"~t") = TRIM(cCurDesc) + " = " + cVal.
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
                    WHEN "Dec" THEN cVal = TRIM(STRING(DECIMAL(ENTRY(2,CODES.Eng_Full,"=")),cFormat)).
                    WHEN "Dat" THEN cVal = TRIM(STRING(DATE(ENTRY(2,CODES.Eng_Full,"=")),cFormat)).
                    WHEN "Log" THEN cVal = TRIM(STRING((ENTRY(2,CODES.Eng_Full,"=")="yes"), (IF cFormat = "" THEN "yes/no" ELSE cFormat))).
                    OTHERWISE       cVal = TRIM(ENTRY(2,CODES.Eng_Full,"=")).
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
      IF cHelp <> "" THEN
         DISPLAY cHelp WITH FRAME MAIN-FRAME.
      ELSE 
         HIDE cHelp IN FRAME MAIN-FRAME.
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
   IF LOOKUP(cType,"CyT,Tbl,Ary") > 0 AND
      (cItem = "" OR 
       (ENTRY(1,CODES.Frn_Short,"|") BEGINS "$M:")) THEN RETURN.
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
      IF LOOKUP(cType, "CyT,Tbl,Ary") > 0 AND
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
RUN lib\CanDoIt.p ("MEDINI", "View", OUTPUT LL_Work).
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
   RUN lib\CanDoIt.p ("MEDINI", "Edit", OUTPUT LL_Edit).
   ASSIGN LC_Action = (IF LL_Edit THEN "Edit" ELSE "View")
          cCopyright = " " + chr(169) + " 1998, Data Quest sal. All rights reserved.".
   RUN enable_UI.
   RUN SetFrame.
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   cNbrParam = TRIM(STRING(nNbrParam,">>>,>>9")) + " Parameters are Defined.".
   DISPLAY cNbrParam WITH FRAME MAIN-FRAME.
   RUN lib\CanDoIt.p ("MEDINI", "Reports", OUTPUT LL_Work).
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddParameter MAIN-FRAME 
PROCEDURE AddParameter :
/*------------------------------------------------------------------------------
  Purpose:     
-----------------------------------------------------------------------------*/
DEF VAR cTable AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN cTable = CODES.Tbl_Name
          LL_Work = NO
          LC_Work = "".
   RUN util\InpChar.w ("Parameter Code",
                       "Enter New Parameter Code...",
                       "X(20)",
                       "System will Duplicate the Selected Parameter to the New one you are Creating, then you will be editing it.",
                       INPUT-OUTPUT LC_Work,
                       INPUT-OUTPUT LL_Work).
   IF LL_Work OR
      LC_Work = "" THEN RETURN "".
   FIND B-CODES WHERE B-CODES.Tbl_Name = cTable
                  AND B-CODES.CODE = LC_Work NO-LOCK NO-ERROR.
   IF AVAILABLE B-CODES THEN DO:
      MESSAGE "Parameter:" LC_Work "Already Exists!" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   CREATE B-CODES.
   BUFFER-COPY   CODES
            TO B-CODES
        ASSIGN B-CODES.CODE = LC_Work.
   FIND CODES WHERE RECID(CODES) = RECID(B-CODES) NO-LOCK NO-ERROR.
   IF AVAILABLE CODES THEN DO:
      RUN util\SetMedParam.w (BUFFER CODES).
      RUN ResetTree.
   END.   
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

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

OCXFile = SEARCH( "MedParam.wrx":U ).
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
ELSE MESSAGE "MedParam.wrx":U SKIP(1)
             "The binary control file could not be found. The controls cannot be loaded."
             VIEW-AS ALERT-BOX TITLE "Controls Not Loaded".

&ENDIF

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DeleteParameter MAIN-FRAME 
PROCEDURE DeleteParameter :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LL_Work = NO.
   MESSAGE "Sure you Want to Delete Selected Parameter?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "".
   DO TRANSACTION:
      FIND CURRENT CODES EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF AVAILABLE CODES THEN DO:
         DELETE CODES.
         RUN ResetTree.
      END.
   END.
END.
RETURN "".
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
  ENABLE Bn_Close cHelp Bn_Help 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintStructure MAIN-FRAME 
PROCEDURE PrintStructure :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR iPage  AS INT  NO-UNDO.
DEF VAR i AS INT NO-UNDO.
DEF VAR iNodeNo AS INT  NO-UNDO.
DEF VAR iLevel  AS INT  NO-UNDO.
DEF VAR iHandle AS INT  NO-UNDO.
DEF VAR hasChildren AS LOG NO-UNDO.
DEF VAR cMargin AS CHAR NO-UNDO.
DEF VAR cHeader AS CHAR NO-UNDO.
DEF VAR iLine  AS INT  NO-UNDO.
DEF VAR iPrvLevel  AS INT INIT 1 NO-UNDO.
DEF VAR kk AS INT NO-UNDO.
DEF VAR OneNodeOnly AS LOG NO-UNDO.
DEF VAR iFromNodeNo AS INT NO-UNDO.
DEF VAR hNextSibling AS INT NO-UNDO.
DEF VAR hLastChild AS INT NO-UNDO.
DEF VAR iPageLength AS INT NO-UNDO.
DEF VAR lFirstTime AS LOG NO-UNDO.
DEF VAR cTopLevel AS CHAR NO-UNDO.
DEF VAR cFileName AS CHAR NO-UNDO.

FORM HEADER
        CAPS(GC_CoName) AT 5 FORMAT "X(70)"
          "Date:" TO 129
          TODAY   TO 140   FORMAT "99/99/9999"     SKIP(1)
          "I  M  S  -  MEDICAL UNDERWRITING STRUCTURE REFERENCE NO:" AT 50 iSerialNo FORMAT "9999999"
          "----------------------------------------------------------------" AT 50
          "Page:" TO 129
          iPage TO 140 FORMAT ">>>,>>9" 
          cCopyright FORMAT "X(80)" AT 59 SKIP(1)
     WITH FRAME REP-Header PAGE-TOP WIDTH 240
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN cTopLevel = ""   cParents = ""   lFirstTime = YES
          LL_Work = no.
   MESSAGE "This will Print the Medical Underiting Structure" SKIP(1)
           "       Sure you want to Proceed?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
   ASSIGN OneNodeOnly = no
          lFirstTime= no.
   SESSION:SET-WAIT-STATE("GENERAL").
   ASSIGN cFileName = GC_Dir + "IMS-MEDUW.prn"
          LI_Work = chCtrlFrame:TreeView4GL:ChildrenNumber(0)
          iLine = 0
          iPage = 0       iPageLength = 60
          cMessage = "".
   OUTPUT STREAM R-STREAM TO VALUE(cFileName) PAGED PAGE-SIZE 80.
   VIEW STREAM R-STREAM FRAME REP-Header.
   VIEW cMessage IN FRAME MAIN-FRAME.
   DO i = 2 TO LI_Work:
      ASSIGN LC_Work = chCtrlFrame:TreeView4GL:GetNode(i - 1)
             iNodeNo = INTEGER(ENTRY(1, LC_Work, chr(1)))
             iHandle = INTEGER(ENTRY(2, LC_Work, chr(1)))
             LC_Work = ENTRY(3, LC_Work, chr(1))
             iLevel = INTEGER(ENTRY(1, LC_Work, "~t"))
             cEntry = ENTRY(2, LC_Work, "~t")
             hasChildren = (chCtrlFrame:TreeView4GL:FirstChild(iHandle) > 0).
      
      IF OneNodeOnly THEN DO:
         IF cMessage:SCREEN-VALUE <> "Scanning Tree..." 
            THEN cMessage:SCREEN-VALUE = "Scanning Tree...".
         IF iNodeNo < iFromNodeNo THEN NEXT.
         IF hNextSibling > 0 AND
            iHandle = hNextSibling THEN LEAVE.
      END.
      IF iLevel < 2 THEN DO:
         IF NOT hasChildren THEN NEXT.
         cHeader = cEntry.
         cMessage = "Printing Page: " + TRIM(STRING(iPage,">>>,>>9")) + " - " + cHeader. 
         DISPLAY cMessage WITH FRAME MAIN-FRAME.
         ASSIGN iPage = iPage + 1
                iLine = 0.
         PAGE STREAM R-STREAM.
      END.

      IF iLevel > 1 THEN DO:
         ASSIGN cMargin = (IF iLevel > 2 THEN FILL(" ",(iLevel - 2) * 2 ) ELSE "") +
                          FILL(" ", (iLevel) * 2) + "|__" /* + FILL("_", iLevel) + 
                          (IF hasChildren 
                              THEN (FILL(" ",iLevel) + "[+] ") 
                              ELSE (FILL(".",iLevel) + "    ")) */
                cEntry = cMargin + " " + cEntry.
      END.
      ELSE DO:
         ASSIGN cEntry = "[+] " + CAPS(cEntry)
                cTopLevel = cEntry.
      END.
      IF iLevel > 0 AND
         hasChildren THEN
         cParents[iLevel] = cEntry.

      IF iLine > iPageLength OR
         (OneNodeOnly AND lFirstTime) THEN DO:
         IF NOT lFirstTime THEN DO:
            PAGE STREAM R-STREAM.
            iPage = iPage + 1.
         END.
         ASSIGN iLine = 0
                cMessage = "Printing Page: " + TRIM(STRING(iPage,">>>,>>9")) + " - " + cHeader.
         DISPLAY cMessage WITH FRAME MAIN-FRAME.
         /* RUN ViewParents. */
         /*
         IF cTopLevel <> "" THEN DO:
            DISPLAY STREAM R-STREAM
                    cTopLevel AT 5 FORMAT "X(200)" 
               WITH FRAME HDR-FRAME NO-BOX NO-LABELS STREAM-IO WIDTH 240.
            DOWN STREAM R-STREAM WITH FRAME HDR-FRAME.
            iLine = iLine + 1.
         END.
         */
         IF iLevel > 1 THEN DO:
            DO kk = 1 TO (iLevel - 1):
               IF cParents[kk] = "" THEN NEXT.
               DISPLAY STREAM R-STREAM
                       cParents[kk] AT 5 FORMAT "X(200)"
                  WITH FRAME HDR-FRAME NO-BOX NO-LABELS STREAM-IO WIDTH 240.
               DOWN STREAM R-STREAM WITH FRAME HDR-FRAME.
               iLine = iLine + 1.
            END.
         END.
         lFirstTime= no.
      END.
      ELSE DO:
         IF iLevel < iPrvLevel THEN DO:
            DISPLAY STREAM R-STREAM
                    "" @ cEntry
               WITH FRAME DET-FRAME NO-BOX NO-LABELS STREAM-IO WIDTH 240.
            DOWN STREAM R-STREAM WITH FRAME DET-FRAME.
            iLine = iLine + 1.
         END.
      END.
      DISPLAY STREAM R-STREAM
              cEntry AT 5 FORMAT "X(200)"
         WITH FRAME DET-FRAME NO-BOX NO-LABELS STREAM-IO WIDTH 240.
      DOWN STREAM R-STREAM WITH FRAME DET-FRAME.
      ASSIGN iLine = iLine + 1.
      iPrvLevel = iLevel.
      IF OneNodeOnly THEN DO:
         IF hLastChild > 0 AND
            iHandle = hLastChild THEN LEAVE.
      END.
      
   END.
   OUTPUT STREAM R-STREAM CLOSE.
   SESSION:SET-WAIT-STATE("").
   HIDE cMessage IN FRAME MAIN-FRAME.
   RUN util\ViewFilD.w (cFileName).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ResetTree MAIN-FRAME 
PROCEDURE ResetTree :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    chCtrlFrame:TreeView4GL:TreeRefresh = false.
    chCtrlFrame:TreeView4GL:Clear().
    chCtrlFrame:TreeView4GL:Enabled = False.
    RUN SetFrame.
    chCtrlFrame:TreeView4GL:Enabled = true.
    chCtrlFrame:TreeView4GL:TreeRefresh = true.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-FRAME 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN cSerialNo = STRING(iSerialNo)
          cTable = "_MED-$T" + cSerialNo + ".INI"
          A = "0" + cTab + "Medical U/W Parameters s/n: " + cSerialNo + cTab + "19~t~t~t" + "|Hdr||"
          iNode = 0.
   IF GL_Develop THEN DO:
      ASSIGN Bn_SetHelp:SENSITIVE = YES
             Bn_SetHelp:VISIBLE = YES
             Bn_Edit:SENSITIVE = YES
             Bn_Edit:VISIBLE = YES
             Bn_Delete:SENSITIVE = YES
             Bn_Delete:VISIBLE = YES
             Bn_Add:SENSITIVE = YES
             Bn_Add:VISIBLE = YES.
   END.
   chCtrlFrame:TreeView4GL:addnodes( A ).
   chCtrlFrame:TreeView4GL:TreeRefresh = false.
   FOR EACH CODES WHERE CODES.Tbl_Name = cTable
                    AND (CODES.Protected = NO OR GL_Develop) NO-LOCK
         BY CODES.Repl_With:
       IF CODES.Eng_Short = "Hdr" THEN DO:
          iNode = LENGTH(TRIM(CODES.Repl_With)) - 1.
          ASSIGN A = TRIM(STRING(iNode)) + cTab + ENTRY(1, CODES.Eng_Full,"=") + cTab + "2,3~t~t~t" + CODES.Code + "|Hdr||"
                 cHeader = CODES.Repl_With.
          chCtrlFrame:TreeView4GL:addnodes( A ).
          NEXT.
       END.
       RUN SetSimpleNode.
       chCtrlFrame:TreeView4GL:addnodes( A ).
       IF (LOOKUP(CODES.Eng_Short, "CyT,Tbl,Ary") > 0) THEN DO:
          ASSIGN LC_Work = ENTRY(2,CODES.Eng_Full,"=")
                 cCodes  = ENTRY(1,LC_Work,"|")
                 cValues = ENTRY(2,LC_Work,"|")
                 LI_Work = NUM-ENTRIES(cCodes)
                 cFormat = CODES.Arb_Short
                 iNode = iNode + 1.
          DO j = 1 TO LI_Work:
             cEntry = ENTRY(j,cCodes).
             RUN SetTableNode.
             chCtrlFrame:TreeView4GL:addnodes( A ).
          END.
          iNode = iNode - 1.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetHelp MAIN-FRAME 
PROCEDURE SetHelp :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cSaved AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Work = NO
          cSaved = cHelp.
   RUN util\InpEdit.w ("Set Help...",
                       "Enter the Required Help for this Parameter...",
                       INPUT-OUTPUT cHelp,
                       INPUT-OUTPUT LL_Work).
   IF NOT LL_Work AND 
      cHelp <> cSaved THEN DO:
      FIND CURRENT CODES EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF AVAILABLE CODES THEN DO:
         ASSIGN CODES.Arb_Full = cHelp.
         FIND CURRENT CODES NO-LOCK NO-ERROR.
      END.
   END.
   ASSIGN cSaved = "".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetParameters MAIN-FRAME 
PROCEDURE SetParameters :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN util\SetMedParam.w (BUFFER CODES).
   IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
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
DEF VAR jNode AS INT NO-UNDO.
DEF VAR cxVal AS CHAR NO-UNDO.
DEF VAR cIcon AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF CODES.Arb_Short = "" OR
      CODES.Eng_Short = "Dat" THEN DO:
      cVal = ENTRY(2,CODES.Eng_Full,"=") NO-ERROR.
      IF ERROR-STATUS:ERROR THEN cVal = "".
   END.
   ELSE DO:
       IF CODES.Eng_Short = "Int" OR
          CODES.Eng_Short = "Dec" THEN DO:
          cVal = TRIM(STRING(DECIMAL(ENTRY(2,CODES.Eng_Full,"=")),CODES.Arb_Short)).
       END.
       ELSE DO:
          IF CODES.Eng_Short = "Log" THEN DO:
             cVal = TRIM(STRING(ENTRY(2,CODES.Eng_Full,"=") = "yes",CODES.Arb_Short)).
          END.
          ELSE DO:
             cVal = TRIM(STRING(ENTRY(2,CODES.Eng_Full,"="),CODES.Arb_Short)).
          END.
       END.
   END.
   IF LOOKUP(CODES.Eng_Short, "CyT,Tbl,Ary") > 0 THEN DO:
      CASE CODES.Eng_Short:
          WHEN "Tbl" THEN ASSIGN cxVal = "Table[ ... ]"
                                 cIcon = "0,1~t~t~t".
          WHEN "Ary" THEN ASSIGN cxVal = "Array[ ... ]"
                                 cIcon = "0,1~t~t~t".
          WHEN "CyT" THEN ASSIGN cxVal = "Currency Rates[ ... ]"
                                 cIcon = "0,1~t~t~t".
      END CASE.
   END.
   ELSE DO:
       ASSIGN cxVal = cVal
              cIcon = (IF lSelectedhasChildren THEN "0,1~t1~t~t" ELSE "17~t17~t~t").
   END.
   A = TRIM(STRING(iNode + 1)) + cTab +
       ENTRY(1,CODES.Eng_Full,"=") + " = " + cxVal + cTab +
       cIcon + CODES.Code + "|" + CODES.Eng_Short + "|" +
       (IF (LOOKUP(CODES.Eng_Short, "CyT,Tbl,Ary") > 0) THEN "" ELSE ENTRY(1,CODES.Eng_Full,"=")) + "|" +
       (IF (LOOKUP(CODES.Eng_Short, "CyT,Tbl,Ary") > 0) THEN "" ELSE ENTRY(2,CODES.Eng_Full,"=")).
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
   CASE CODES.Eng_Short:
        WHEN "CyT" THEN DO:
            FIND CURRENCY WHERE CURRENCY.Cur_Code = cEntry NO-LOCK NO-ERROR.
            ASSIGN cDesc = (IF NOT AVAILABLE CURRENCY
                               THEN ("C/Y: " + cEntry + " Not Found!")
                               ELSE (cEntry + " - " + CURRENCY.Cur_Desc + " (" + CURRENCY.Cur_Short + ")"))
                   cVal  = (IF cFormat  = ""
                               THEN TRIM(STRING(DECIMAL(ENTRY(j,cValues))))
                               ELSE TRIM(STRING(DECIMAL(ENTRY(j,cValues)),cFormat)))
                   A = TRIM(STRING(iNode + 1)) + cTab + 
                       cDesc + " = " + cVal + cTab +
                       "17~t17~t~t" +
                       CODES.Code + "|" + CODES.Eng_Short + "|" +
                       cEntry + "|" + cVal.
         END.
        WHEN "Tbl" THEN DO:
             ASSIGN cCodesTable = ENTRY(1,CODES.Frn_Short,"|")
                    cCodeType = ENTRY(2,CODES.Frn_Short,"|").
             FIND V-CODES WHERE V-CODES.Tbl_Name = cCodesTable
                            AND V-CODES.CODE = cEntry NO-LOCK NO-ERROR.
             ASSIGN cDesc = (IF NOT AVAILABLE V-CODES
                                THEN ("Code: " + cEntry + " Not Found in Table [" + cCodesTable + "]")
                                ELSE (cEntry + " - " + V-CODES.Eng_Full)).
             CASE cCodeType:
                  WHEN "Int" OR
                  WHEN "Dec" THEN DO: 
                       cVal  = (IF cFormat  = ""
                                   THEN TRIM(STRING(DECIMAL(ENTRY(j,cValues))))
                                   ELSE TRIM(STRING(DECIMAL(ENTRY(j,cValues)),cFormat))).
                   END.
                  WHEN "Chr" THEN DO:
                       cVal  = (IF cFormat  = ""
                                   THEN TRIM(STRING((ENTRY(j,cValues))))
                                   ELSE TRIM(STRING((ENTRY(j,cValues)),cFormat))).
                   END.
                  WHEN "Log" THEN DO:
                       cVal  = (IF cFormat  = ""
                                   THEN TRIM(STRING((ENTRY(j,cValues) = "yes"),"yes/no"))
                                   ELSE TRIM(STRING((ENTRY(j,cValues) = "yes"),cFormat))).
                   END.
                  WHEN "Dat" THEN DO:
                       cVal  = (ENTRY(j,cValues)).
                   END.             
             END CASE.
             ASSIGN A = TRIM(STRING(iNode + 1)) + cTab + 
                        cDesc + " = " + cVal + cTab +
                        "20~t20~t~t" +
                        CODES.Code + "|" + CODES.Eng_Short + "|" +
                        cEntry + "|" + cVal.
         END.
        WHEN "Ary" THEN DO:
             IF ENTRY(1,CODES.Frn_Short,"|") BEGINS "$M:" THEN DO:
                 ASSIGN A = TRIM(STRING(iNode + 1)) + cTab + 
                            cDesc + " = " + "[...]" + cTab +
                            "13~t13~t~t" +
                            CODES.Code + "|" + CODES.Eng_Short + "|" +
                            "[...]" + "|" + cVal.
             END.
             ELSE DO:
                 ASSIGN cCodesTable = ENTRY(1,CODES.Frn_Short,"|")
                        cCodeType = ENTRY(2,CODES.Frn_Short,"|")
                        cDesc = "Item [" + TRIM(STRING(j)) + "]".
                 CASE cCodeType:
                      WHEN "Int" OR
                      WHEN "Dec" THEN DO: 
                           cVal  = (IF cFormat  = ""
                                       THEN TRIM(STRING(DECIMAL(ENTRY(j,cValues))))
                                       ELSE TRIM(STRING(DECIMAL(ENTRY(j,cValues)),cFormat))).
                       END.
                      WHEN "Chr" THEN DO:
                           cVal  = (IF cFormat  = ""
                                       THEN TRIM((ENTRY(j,cValues)))
                                       ELSE TRIM(STRING((ENTRY(j,cValues)),cFormat))).
                       END.
                      WHEN "Log" THEN DO:
                           cVal  = (IF cFormat  = ""
                                       THEN TRIM(STRING((ENTRY(j,cValues) = "yes"),"yes/no"))
                                       ELSE TRIM(STRING((ENTRY(j,cValues) = "yes"),cFormat))).
                       END.
                      WHEN "Dat" THEN DO:
                           cVal  = (ENTRY(j,cValues)).
                       END.             
                 END CASE.
                 ASSIGN A = TRIM(STRING(iNode + 1)) + cTab + 
                            cDesc + " = " + cVal + cTab +
                            "13~t13~t~t" +
                            CODES.Code + "|" + CODES.Eng_Short + "|" +
                            cEntry + "|" + cVal.
             END.
         END.
   END CASE.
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
DEF VAR i AS INT NO-UNDO.
DEF VAR cWork AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   CASE cType:
        WHEN "Int" THEN DO:
             LI_Work = INTEGER(REPLACE(cItemValue,"%","")).
             RUN util\InpInt.w (cItem, "Parameter: " + cItem, 
                                (IF cFormat = ""
                                    THEN ">>>,>>>,>>9"
                                    ELSE cFormat),
                                cHelp,
                                INPUT-OUTPUT LI_Work).
            cItemValue = TRIM(STRING(LI_Work)).
         END.
        WHEN "Dec" THEN DO:
             LD_Work = DECIMAL(REPLACE(cItemValue, "%","")).
             RUN util\InpDec.w (cItem, "Parameter: " + cItem, 
                                (IF cFormat = ""
                                    THEN ">>>,>>>,>>9.99<"
                                    ELSE cFormat),
                                cHelp,
                                INPUT-OUTPUT LD_Work).
            cItemValue = TRIM(STRING(LD_Work)).
         END.
        WHEN "Dat" THEN DO:
             LD_Date = DATE(cItemValue) NO-ERROR.
             IF ERROR-STATUS:ERROR THEN LD_Date = ?.
             RUN util\InpDate.w (cItem, "Parameter: " + cItem, 
                                 "99/99/9999",
                                cHelp,
                                INPUT-OUTPUT LD_Date).
            cItemValue = STRING(LD_Date,"99/99/9999").
         END.
        WHEN "Chr" THEN DO:
             ASSIGN LC_Work = cItemValue
                    LL_Work = no.
             RUN util\InpChar.w (cItem, "Parameter: " + cItem, 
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
             RUN util\InpLog.w (cItem, "Parameter: " + cItem, 
                                (IF cFormat = ""
                                    THEN "yes/no"
                                    ELSE cFormat),
                                cHelp,
                                INPUT-OUTPUT LL_Work).
            IF LL_Work <> ? THEN DO:
               cItemValue = STRING(LL_Work, "yes/no").
            END.
         END.
        WHEN "CyT" THEN DO:
             FIND CURRENCY WHERE CURRENCY.Cur_Code = cItem NO-LOCK NO-ERROR.
             ASSIGN LC_Work = (IF AVAILABLE CURRENCY THEN CURRENCY.Cur_Desc ELSE "C/Y: " + cItem + " Not Found!")
                    LD_Work = DECIMAL(REPLACE(cItemValue,"%","")).
             RUN util\InpDec.w (LC_Work, "Parameter for Currency: " + cItem, 
                                (IF cFormat = ""
                                    THEN ">>>,>>>,>>9.99<"
                                    ELSE cFormat),
                                cHelp,
                                INPUT-OUTPUT LD_Work).
            cItemValue = TRIM(STRING(LD_Work)).
         END.
       WHEN "Tbl" OR
       WHEN "Ary" THEN DO:
            ASSIGN cCodesTable = ENTRY(1, CODES.Frn_Short, "|")
                   cCodeType   = ENTRY(2, CODES.Frn_Short, "|").
            IF cCodesTable BEGINS "$A:" THEN DO:
               cWork = "Item [" + cItem + "]".
            END.
            ELSE DO:
                FIND V-CODES WHERE V-CODES.Tbl_Name = cCodesTable
                               AND V-CODES.CODE = cItem NO-LOCK NO-ERROR.
                ASSIGN cWork = (IF AVAILABLE V-CODES THEN V-CODES.Eng_Full ELSE "Code: " + cItem + " Not Found in Table [" + cCodesTable + "]").
            END.
            CASE cCodeType:
                 WHEN "Chr" THEN DO:
                     ASSIGN LC_Work = cItemValue
                            LL_Work = no.
                     RUN util\InpChar.w (cWork, "Parameter: " + cItem, 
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
                    RUN util\InpLog.w (cWork, "Parameter: " + cItem, 
                                       (IF cFormat = ""
                                           THEN "yes/no"
                                           ELSE cFormat),
                                       cHelp,
                                       INPUT-OUTPUT LL_Work).

                    IF LL_Work <> ? THEN DO:
                       cItemValue = STRING(LL_Work, "yes/no").
                    END.
                END.
                WHEN "Dat" THEN DO:
                    LD_Date = DATE(cItemValue) NO-ERROR.
                    IF ERROR-STATUS:ERROR THEN LD_Date = ?.
                    RUN util\InpDate.w (cWork, "Parameter: " + cItem, 
                                        "99/99/9999",
                                       cHelp,
                                       INPUT-OUTPUT LD_Date).
                    cItemValue = STRING(LD_Date,"99/99/9999").
                END.
                OTHERWISE DO:
                     LD_Work = DECIMAL(REPLACE(cItemValue,"%","")).
                     RUN util\InpDec.w (cWork, "Parameter for Code: " + cItem, 
                                        (IF cFormat = ""
                                            THEN ">>>,>>>,>>9.99"
                                            ELSE cFormat),
                                        cHelp,
                                        INPUT-OUTPUT LD_Work).
                     cItemValue = TRIM(STRING(LD_Work)).
                END.
            END CASE.
        END.
   END CASE.
   FIND B-CODES WHERE RECID(B-CODES) = RECID(CODES) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE B-CODES THEN DO:
      IF LOOKUP(cType,"CyT,Tbl,Ary") = 0 THEN DO:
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
            ASSIGN LC_Work = ENTRY(2,B-CODES.Eng_Full,"=")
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
      MESSAGE "Parameter is being Changed by " SKIP
              "Another User, Please Try Later!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.
   APPLY "ENTRY" TO CtrlFrame.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

