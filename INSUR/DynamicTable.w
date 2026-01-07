&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg


/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE t-codes NO-UNDO LIKE CODES.



&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
         File: DynamicTable.w
  Description: Loads all the records of any input table and enables the user to edit them
       Author: Nazo M
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\GetProg.i}

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\UIBisRUN.i}
    DEF VAR hBuffer AS HANDLE NO-UNDO.
    FIND UWQSTION WHERE UR_CODE = "m"
                    AND qs_cODE = "27"
                    AND qs_sCODE = "01" NO-LOCK NO-ERROR.
    IF AVAIL UWQSTION THEN ASSIGN hBuffer = BUFFER UWQSTION:HANDLE.
&ELSE
    DEF INPUT PARAMETER hBuffer AS HANDLE NO-UNDO.
&ENDIF

/* Local Variable Definitions ---         */
DEF VAR LL_CHANGES  AS LOG      NO-UNDO.
DEF VAR LL_Work     AS LOG      NO-UNDO.
DEF VAR i           AS INT      NO-UNDO.
DEF VAR hField      AS HANDLE   NO-UNDO.
DEF VAR cFieldName  AS CHAR     NO-UNDO.
DEF VAR cFieldValue AS CHAR     NO-UNDO.
DEF VAR LC_NoEdit   AS CHAR     NO-UNDO.

DEFINE TEMP-TABLE T-Fields NO-UNDO
    FIELD FieldName          AS CHAR
    FIELD FieldDesc          AS CHAR
    FIELD FieldValue         AS CHAR
    FIELD FieldType          AS CHAR 
    FIELD FieldFormat        AS CHAR 
    FIELD FieldIndex         AS INT  
    FIELD ISModified         AS LOG
    FIELD ISExtent           AS LOG
    FIELD ExtNum             AS INT 
        
        INDEX T-FIELD   FieldIndex
                        FieldName.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of designated FRAME-NAME and/or first browse and/or first query */
&Scoped-define FRAME-NAME Main-Dlg
&Scoped-define BROWSE-NAME Main-Brw

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-Fields

/* Definitions for BROWSE Main-Brw                                      */
&Scoped-define FIELDS-IN-QUERY-Main-Brw T-Fields.FieldName T-Fields.FieldDesc T-Fields.FieldValue /*WIDTH 14*/ /*   
&Scoped-define ENABLED-FIELDS-IN-QUERY-Main-Brw T-FUNDUNITS.SaleUnits   */   
&Scoped-define ENABLED-TABLES-IN-QUERY-Main-Brw T-FUNDUNITS
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-Main-Brw T-FUNDUNITS
&Scoped-define SELF-NAME Main-Brw
&Scoped-define QUERY-STRING-Main-Brw FOR EACH T-Fields WHERE T-Fields.FieldIndex <> 99 USE-INDEX T-FIELD
&Scoped-define OPEN-QUERY-Main-Brw OPEN QUERY {&SELF-NAME} FOR EACH T-Fields WHERE T-Fields.FieldIndex <> 99 USE-INDEX T-FIELD.
&Scoped-define TABLES-IN-QUERY-Main-Brw T-Fields
&Scoped-define FIRST-TABLE-IN-QUERY-Main-Brw T-Fields


/* Definitions for BROWSE Sub-Brw                                       */
&Scoped-define FIELDS-IN-QUERY-Sub-Brw T-Fields.FieldName T-Fields.FieldDesc T-Fields.FieldValue /*WIDTH 14*/ /*   
&Scoped-define ENABLED-FIELDS-IN-QUERY-Sub-Brw T-FUNDUNITS.SaleUnits   */   
&Scoped-define ENABLED-TABLES-IN-QUERY-Sub-Brw T-FUNDUNITS
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-Sub-Brw T-FUNDUNITS
&Scoped-define SELF-NAME Sub-Brw
&Scoped-define QUERY-STRING-Sub-Brw FOR EACH T-Fields WHERE T-Fields.FieldIndex = 99 USE-INDEX T-FIELD
&Scoped-define OPEN-QUERY-Sub-Brw OPEN QUERY {&SELF-NAME} FOR EACH T-Fields WHERE T-Fields.FieldIndex = 99 USE-INDEX T-FIELD.
&Scoped-define TABLES-IN-QUERY-Sub-Brw T-Fields
&Scoped-define FIRST-TABLE-IN-QUERY-Sub-Brw T-Fields


/* Definitions for DIALOG-BOX Main-Dlg                                  */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Main-Dlg ~
    ~{&OPEN-QUERY-Main-Brw}~
    ~{&OPEN-QUERY-Sub-Brw}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Sub-Brw cValueView Tbl_name B_Edit ~
Btn_Cancel B_Save Main-Brw RECT-157 
&Scoped-Define DISPLAYED-OBJECTS cValueView Tbl_name 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-6 B_Add B_Edit B_Save 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "Edit":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Save 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_h":U
     LABEL "Save":L 
     SIZE 5.6 BY 1.24.

DEFINE VARIABLE cValueView AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 151.2 BY 3.43 TOOLTIP "Field Value"
     BGCOLOR 15 FGCOLOR 1 FONT 6 NO-UNDO.

DEFINE VARIABLE Tbl_name AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 117.6 BY 1
     BGCOLOR 8 FGCOLOR 0 FONT 10 NO-UNDO.

DEFINE RECTANGLE RECT-157
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 151.6 BY 1.95.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY Main-Brw FOR 
      T-Fields SCROLLING.

DEFINE QUERY Sub-Brw FOR 
      T-Fields SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE Main-Brw
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS Main-Brw Main-Dlg _FREEFORM
  QUERY Main-Brw DISPLAY
      T-Fields.FieldName      FORMAT "X(20)" LABEL "Key Field Name"     
T-Fields.FieldDesc      FORMAT "X(40)" LABEL "Description"              
T-Fields.FieldValue     FORMAT "X(40)" /*WIDTH 14*/ LABEL "Value"       
     
     /* ENABLE T-FUNDUNITS.SaleUnits      */
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 151.2 BY 5.86
         BGCOLOR 15 FGCOLOR 0 FONT 4 FIT-LAST-COLUMN.

DEFINE BROWSE Sub-Brw
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS Sub-Brw Main-Dlg _FREEFORM
  QUERY Sub-Brw DISPLAY
      T-Fields.FieldName      FORMAT "X(20)" LABEL "Field Name"       
T-Fields.FieldDesc      FORMAT "X(40)" LABEL "Description"            
T-Fields.FieldValue     FORMAT "X(200)" /*WIDTH 14*/ LABEL "Value"     
     
     /* ENABLE T-FUNDUNITS.SaleUnits      */
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 151.2 BY 13.1
         BGCOLOR 15 FGCOLOR 1 FONT 4 FIT-LAST-COLUMN.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     Sub-Brw AT ROW 9.48 COL 2.8 WIDGET-ID 100
     cValueView AT ROW 22.86 COL 3 NO-LABEL WIDGET-ID 122 NO-TAB-STOP 
     Tbl_name AT ROW 1.67 COL 24.4 COLON-ALIGNED NO-LABEL WIDGET-ID 120 NO-TAB-STOP 
     B_Add AT ROW 1.52 COL 4.2 HELP
          "Add a New Record" WIDGET-ID 8
     B_Edit AT ROW 1.52 COL 10.2 HELP
          "Edit/Modify Selected Record" WIDGET-ID 12
     Btn_Cancel AT ROW 1.52 COL 146.4 HELP
          "Exit this Process" WIDGET-ID 16
     B_Save AT ROW 1.52 COL 16.2 HELP
          "Save Table to Disk" WIDGET-ID 54
     Main-Brw AT ROW 3.33 COL 2.8 WIDGET-ID 200
     RECT-157 AT ROW 1.19 COL 2.6 WIDGET-ID 14
     SPACE(1.39) SKIP(23.42)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Update Codes".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: t-codes T "?" NO-UNDO ims CODES
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
   FRAME-NAME Custom                                                    */
/* BROWSE-TAB Sub-Brw 1 Main-Dlg */
/* BROWSE-TAB Main-Brw B_Save Main-Dlg */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE
       FRAME Main-Dlg:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON B_Add IN FRAME Main-Dlg
   NO-ENABLE 6                                                          */
/* SETTINGS FOR BUTTON B_Edit IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR BUTTON B_Save IN FRAME Main-Dlg
   6                                                                    */
ASSIGN 
       cValueView:READ-ONLY IN FRAME Main-Dlg        = TRUE.

ASSIGN 
       Tbl_name:READ-ONLY IN FRAME Main-Dlg        = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE Main-Brw
/* Query rebuild information for BROWSE Main-Brw
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-Fields WHERE T-Fields.FieldIndex <> 99 USE-INDEX T-FIELD.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE Main-Brw */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE Sub-Brw
/* Query rebuild information for BROWSE Sub-Brw
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-Fields WHERE T-Fields.FieldIndex = 99 USE-INDEX T-FIELD.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE Sub-Brw */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Update Codes */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Update Codes */
DO: 
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Update Codes */
DO:
    RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Main-Dlg
ON CHOOSE OF Btn_Cancel IN FRAME Main-Dlg /* Done */
DO:
  IF LL_CHANGES THEN DO:
     LL_Work = no.
     MESSAGE "Sure you want to Leave without Saving your Changes?"
             VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
             TITLE "Please Confirm..."
             UPDATE LL_Work.
     IF NOT LL_Work THEN APPLY "CHOOSE" TO B_Save.
  END.
  APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit Main-Dlg
ON CHOOSE OF B_Edit IN FRAME Main-Dlg /* Edit */
DO:
 IF LOOKUP(T-Fields.FieldName,LC_NoEdit) = 0 THEN DO:
      RUN OPEN_Window.
      APPLY "ENTRY" TO Main-Brw IN FRAME Main-Dlg.
      APPLY "ENTRY" TO Sub-Brw IN FRAME Main-Dlg.
             Main-Brw:REFRESH().
             Sub-Brw:REFRESH().
 END.
 ELSE MESSAGE "Cannot Edit".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Save Main-Dlg
ON CHOOSE OF B_Save IN FRAME Main-Dlg /* Save */
DO:
  RUN SAVE_Table.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME Main-Brw
&Scoped-define SELF-NAME Main-Brw
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Brw Main-Dlg
ON MOUSE-SELECT-DBLCLICK OF Main-Brw IN FRAME Main-Dlg
DO:
  APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Brw Main-Dlg
ON ROW-DISPLAY OF Main-Brw IN FRAME Main-Dlg
DO:
     IF  LOOKUP(T-Fields.FieldName, hbuffer:KEYS) > 0 THEN DO:
          ASSIGN T-Fields.FieldName:BGCOLOR IN BROWSE MAIN-BRW = 11     
                 T-Fields.FieldDesc:BGCOLOR IN BROWSE MAIN-BRW = 11     
                 T-Fields.FieldValue:BGCOLOR IN BROWSE MAIN-BRW = 11
                 T-Fields.FieldName:FGCOLOR IN BROWSE MAIN-BRW = 0     
                 T-Fields.FieldDesc:FGCOLOR IN BROWSE MAIN-BRW = 0     
                 T-Fields.FieldValue:FGCOLOR IN BROWSE MAIN-BRW = 0. 
     END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Brw Main-Dlg
ON VALUE-CHANGED OF Main-Brw IN FRAME Main-Dlg
DO:
    IF AVAILABLE T-Fields THEN DO:
       ASSIGN cValueView:BGCOLOR = 11
           cValueView:SCREEN-VALUE = T-Fields.FieldValue.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME Sub-Brw
&Scoped-define SELF-NAME Sub-Brw
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Sub-Brw Main-Dlg
ON MOUSE-SELECT-DBLCLICK OF Sub-Brw IN FRAME Main-Dlg
DO:
  APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Sub-Brw Main-Dlg
ON VALUE-CHANGED OF Sub-Brw IN FRAME Main-Dlg
DO:
  IF AVAILABLE T-Fields THEN DO:
      ASSIGN cValueView:BGCOLOR = 15
          cValueView:SCREEN-VALUE = T-Fields.FieldValue.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME Main-Brw
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
IF NOT hBuffer:AVAIL THEN RETURN "".
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN enable_UI.
   RUN initialize.
   WAIT-FOR CHOOSE OF Btn_Cancel IN FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

/*&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
&ENDIF
*/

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
  DISPLAY cValueView Tbl_name 
      WITH FRAME Main-Dlg.
  ENABLE Sub-Brw cValueView Tbl_name B_Edit Btn_Cancel B_Save Main-Brw RECT-157 
      WITH FRAME Main-Dlg.
  VIEW FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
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
DO WITH FRAME main-dlg:
    DEF VAR Li          AS INT NO-UNDO.
    DEF VAR LC_VarTemp  AS CHAR NO-UNDO.
    DEF VAR LC_Index    AS CHAR NO-UNDO.

    ASSIGN tbl_name:SCREEN-VALUE = "TABLE: " + hBuffer:TABLE
           LC_NoEdit    = "Pol_Serno,Sub_Serno,ComSerNo"
           LC_Index     = hbuffer:KEYS.

    IF LC_Index = "rowid" THEN DO: 
        ASSIGN LC_Index = "".
        FIND _file  WHERE _file._file-name = hBuffer:TABLE NO-LOCK NO-ERROR.
        IF AVAIL _FILE THEN DO:
            FIND FIRST _index WHERE RECID(_index) = _File._Prime-index NO-LOCK NO-ERROR.
            IF AVAIL _index THEN DO:
                FOR EACH _index-field OF _index NO-LOCK,                          
                     FIRST _field OF _index-field :                               
                     ASSIGN LC_index = LC_Index + _Field._field-name + ",".       
                END.
            END.
        END.
    END.
    
    DO i = 1 TO hBuffer:NUM-FIELDS:
        ASSIGN hField = hBuffer:BUFFER-FIELD(i)
               cFieldName = hField:NAME.
        IF hfield:EXTENT > 0 THEN DO:
            DO li = 1 TO hfield:EXTENT:  
                ASSIGN LC_VarTemp = hField:BUFFER-VALUE[li].
                CREATE T-Fields. 
                ASSIGN T-Fields.FieldName    = hField:NAME
                       T-Fields.FieldDesc    = hField:LABEL + "-" + STRING(Li)
                       T-Fields.FieldValue   = LC_VarTemp
                       T-Fields.FieldType    = hField:DATA-TYPE
                       T-Fields.FieldFormat  = hField:FORMAT
                       T-Fields.ISModified   = NO
                       T-Fields.FieldIndex   = (IF LOOKUP(T-Fields.FieldName, LC_Index) = 0 THEN 99 ELSE LOOKUP(T-Fields.FieldName, LC_Index))
                       T-Fields.IsExtent     = (hfield:EXTENT > 0) 
                       T-Fields.ExtNum       = Li.
            END.
        END.
        ELSE DO:
                ASSIGN LC_VarTemp = STRING(hField:BUFFER-VALUE).
                CREATE T-Fields. 
                ASSIGN T-Fields.FieldName    = hField:NAME
                       T-Fields.FieldDesc    = hField:LABEL
                       T-Fields.FieldValue   = LC_VarTemp
                       T-Fields.FieldType    = hField:DATA-TYPE
                       T-Fields.FieldFormat  = hField:FORMAT
                       T-Fields.ISModified   = NO
                       T-Fields.FieldIndex   = (IF LOOKUP(T-Fields.FieldName, LC_Index) = 0 THEN 99 ELSE LOOKUP(T-Fields.FieldName, LC_Index))
                       T-Fields.IsExtent     = (hfield:EXTENT > 0) .
        END.
    END.
    
   FIND FIRST T-Fields NO-ERROR.
   IF AVAIL T-Fields THEN DO:
       {&OPEN-QUERY-Main-Brw}   
       {&OPEN-QUERY-Sub-Brw} 
   END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Window Main-Dlg 
PROCEDURE Open_Window :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_cvalue   AS CHAR NO-UNDO.
DEF VAR ll_cancel   AS LOG  NO-UNDO.
DEF VAR Li_CVALUE   AS INT  NO-UNDO.
DEF VAR LD_cValue   AS DEC  NO-UNDO.
DEF VAR LD_cDate    AS DATE NO-UNDO.
DEF VAR LL_cValue   AS LOG  NO-UNDO.
DEF VAR LC_temp     AS CHAR NO-UNDO.

        CASE t-Fields.FieldType:
                     WHEN "Character"  THEN DO:
                              ASSIGN LC_cValue  = t-Fields.fieldvalue.
                              IF LENGTH(TRIM(LC_cValue)) < 40 THEN DO:
                                 RUN UTIL\InpChar.w(T-Fields.FieldName,
                                                    "Update " + T-Fields.FieldName,
                                                    "X(200)", "", 
                                                    INPUT-OUTPUT LC_CVALUE, 
                                                    INPUT-OUTPUT LL_CANCEL).
                              END.
                              ELSE DO:
                                  RUN UTIL\InpLargeEdit.w(T-Fields.FieldName,
                                                          "Update " + T-Fields.FieldName,
                                                          INPUT-OUTPUT LC_CVALUE, 
                                                          INPUT-OUTPUT LL_CANCEL).
                              END.
                              IF NOT LL_Changes THEN LL_CHANGES = (t-Fields.fieldvalue <> LC_CVALUE).
                              IF NOT LL_CANCEL THEN ASSIGN T-Fields.ISModified = YES.
                              ASSIGN LL_CANCEL = NO
                                     t-Fields.fieldvalue = LC_CVALUE.
                     END.
                     WHEN "Integer" THEN DO:
                              ASSIGN LI_cValue  = INTEGER(t-Fields.fieldvalue).
                              RUN UTIL\InpInt.w(T-Fields.FieldName,"Select " + T-Fields.FieldName,
                                                  T-Fields.FieldFormat ,
                                                  "", INPUT-OUTPUT Li_CVALUE).
                              IF NOT LL_Changes THEN LL_CHANGES = (t-Fields.fieldvalue <> string(Li_CVALUE)).
                              IF NOT LL_CANCEL THEN ASSIGN T-Fields.ISModified = YES.
                              ASSIGN LL_CANCEL = NO
                                     t-Fields.fieldvalue = string(Li_CVALUE).
                     END.
                     WHEN "Decimal" THEN DO:
                              ASSIGN LD_cValue  = DECIMAL(t-Fields.fieldvalue).
                              RUN UTIL\Inpdec.w(T-Fields.FieldName,"Select " + T-Fields.FieldName,
                                                  T-Fields.FieldFormat ,
                                                  "", INPUT-OUTPUT LD_CVALUE).
                              IF NOT LL_Changes THEN LL_CHANGES = (t-Fields.fieldvalue <> STRING(LD_CVALUE)).
                              IF NOT LL_CANCEL THEN ASSIGN T-Fields.ISModified = YES.
                              ASSIGN LL_CANCEL = NO
                                     T-Fields.fieldvalue = STRING(LD_CVALUE).
                     END.
                     WHEN "Date" THEN DO:
                              ASSIGN LD_cDate   = DATE(t-Fields.fieldvalue).
                              RUN UTIL\Inpdate.w(T-Fields.FieldName,"Select " + T-Fields.FieldName,
                                                  T-Fields.FieldFormat ,
                                                  "", INPUT-OUTPUT LD_cDate).
                              IF NOT LL_Changes THEN LL_CHANGES = (t-Fields.fieldvalue <> string(Ld_Cdate)). 
                              IF NOT LL_CANCEL THEN ASSIGN T-Fields.ISModified = YES.
                              ASSIGN LL_CANCEL = NO
                                     T-Fields.fieldvalue = string(Ld_Cdate).
                     END.
                     WHEN "Logical" THEN DO:
                              ASSIGN LL_cValue  = (t-Fields.fieldvalue = "yes").
                              RUN UTIL\Inplog.w(T-Fields.FieldName,"Select " + T-Fields.FieldName,
                                                  T-Fields.FieldFormat ,
                                                  "", INPUT-OUTPUT LL_cValue).
                              IF NOT LL_Changes THEN LL_CHANGES = (t-Fields.fieldvalue <> STRING(Ll_CVALUE)). 
                              IF NOT LL_CANCEL THEN ASSIGN T-Fields.ISModified = YES.
                              ASSIGN LL_CANCEL = NO
                                     T-Fields.fieldvalue = STRING(Ll_CVALUE).
                     END.
                     OTHERWISE DO:
                         MESSAGE "Type Not Implimented Yet".
                     END.
            END CASE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Save_Table Main-Dlg 
PROCEDURE Save_Table :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR li AS INT NO-UNDO.
DEF BUFFER B-Fields FOR T-Fields.
DO TRANSACTION 
   ON ERROR  UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR":
     hBuffer:FIND-CURRENT(EXCLUSIVE-LOCK).
     DO i = 1 TO hBuffer:NUM-FIELDS:
         ASSIGN hField = hBuffer:BUFFER-FIELD(i).

    
         FIND FIRST T-Fields WHERE /* T-Fields.FieldIndex = 99 AND*/
                                    T-Fields.FieldName = hField:NAME NO-LOCK NO-ERROR.

              IF AVAIL T-Fields THEN DO: 
                      CASE t-Fields.FieldType:
                               WHEN "Character" THEN DO:
                                    IF T-Fields.Isextent THEN DO:
                                        FOR EACH B-Fields WHERE B-Fields.FieldName  = T-Fields.FieldName NO-LOCK:
                                           ASSIGN hField:BUFFER-VALUE[B-Fields.ExtNum] = B-Fields.fieldvalue.
                                        END.
                                    END.
                                    ELSE ASSIGN hField:BUFFER-VALUE  = t-Fields.fieldvalue.
                               END.
                               WHEN "Integer" THEN DO:

                                    IF T-Fields.Isextent THEN DO:
                                         FOR EACH B-Fields WHERE B-Fields.FieldName  = T-Fields.FieldName NO-LOCK:
                                           ASSIGN hField:BUFFER-VALUE[B-Fields.ExtNum] = INT(B-Fields.fieldvalue).
                                         END.
                                    END.
                                    ELSE ASSIGN hField:BUFFER-VALUE  = INTEGER(t-Fields.fieldvalue).
                               END.
                               WHEN "Decimal" THEN DO:
                                    IF T-Fields.Isextent THEN DO:
                                        FOR EACH B-Fields WHERE B-Fields.FieldName  = T-Fields.FieldName NO-LOCK:
                                           ASSIGN hField:BUFFER-VALUE[B-Fields.ExtNum] = DEC(B-Fields.fieldvalue).
                                        END.
                                    END.
                                    ELSE ASSIGN hField:BUFFER-VALUE  = DECIMAL(t-Fields.fieldvalue).
                               END.
                               WHEN "Date" THEN DO:
                                    IF T-Fields.Isextent THEN DO:
                                        FOR EACH B-Fields WHERE B-Fields.FieldName  = T-Fields.FieldName NO-LOCK:
                                           ASSIGN hField:BUFFER-VALUE[B-Fields.ExtNum] = DATE(B-Fields.fieldvalue).
                                        END.
                                    END.
                                    ELSE ASSIGN hField:BUFFER-VALUE   = DATE(t-Fields.fieldvalue).
                               END.
                               WHEN "Logical" THEN DO:
                                    IF T-Fields.Isextent THEN DO:
                                        FOR EACH B-Fields WHERE B-Fields.FieldName  = T-Fields.FieldName NO-LOCK:
                                           ASSIGN hField:BUFFER-VALUE[B-Fields.ExtNum] = (B-Fields.fieldvalue = "yes").
                                        END.
                                    END.
                                    ELSE ASSIGN hField:BUFFER-VALUE  = (t-Fields.fieldvalue = "yes").
                               END.
                     END CASE.
              END.
     END.
 IF gl_Develop THEN MESSAGE "SAVED".
 ASSIGN LL_CHANGES = NO.
 APPLY "CHOOSE" TO Btn_Cancel IN FRAME Main-Dlg.
END.
 
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

