&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v9r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------

  File: 

  Description: 

  Input Parameters:
      <none>

  Output Parameters:
      <none>

  Author: 

  Created: 
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress AppBuilder.       */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */
DEF PARAMETER BUFFER CODES FOR CODES.

/* Local Variable Definitions ---                                       */

DEF VAR cType AS CHAR NO-UNDO.
DEF VAR cTblType AS CHAR NO-UNDO.
DEF VAR LL_Error AS LOG NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS cHeader cLabel CB_Type cOrder cFormat ~
LL_Protected cCodes cValues cHelp cWordIndex B_OK B_Cancel 
&Scoped-Define DISPLAYED-OBJECTS cHeader cLabel CB_Type cTableName ~
CB_TblType cOrder cFormat LL_Protected cCodes cValues cHelp cWordIndex ~
cCode 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 cLabel cTableName cOrder cFormat LL_Protected cCodes ~
cValues cHelp cWordIndex 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 14 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON B_OK AUTO-GO 
     LABEL "Save" 
     SIZE 14 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE CB_TblType AS CHARACTER FORMAT "X(256)":U 
     LABEL "Element Type" 
     VIEW-AS COMBO-BOX INNER-LINES 6
     LIST-ITEMS "","Chr - Character","Int - Integer","Dec - Decimal","Log - Logical","Dat - Date" 
     DROP-DOWN-LIST
     SIZE 20.4 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE CB_Type AS CHARACTER FORMAT "X(256)":U INITIAL "Chr - Character" 
     LABEL "Type" 
     VIEW-AS COMBO-BOX INNER-LINES 8
     LIST-ITEMS "Chr - Character","Int - Integer","Dec - Decimal","Log - Logical","Dat - Date","Tbl - Table","Ary - Array","CyT - C/Y Rates" 
     DROP-DOWN-LIST
     SIZE 20.4 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cCodes AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 104.4 BY 2.43
     BGCOLOR 15 FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE cHeader AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL NO-BOX
     SIZE 104.2 BY 2.71 NO-UNDO.

DEFINE VARIABLE cHelp AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 104.4 BY 3.86
     BGCOLOR 15 FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE cValues AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 104.4 BY 2.43
     BGCOLOR 15 FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE cWordIndex AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 89.8 BY 4
     BGCOLOR 15 FGCOLOR 3  NO-UNDO.

DEFINE VARIABLE cCode AS CHARACTER FORMAT " X(20)":U 
     LABEL "Parameter Code" 
      VIEW-AS TEXT 
     SIZE 20.4 BY .62
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cFormat AS CHARACTER FORMAT "X(25)":U 
     LABEL "Format" 
     VIEW-AS FILL-IN 
     SIZE 28 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cLabel AS CHARACTER FORMAT "X(256)":U 
     LABEL "Label" 
     VIEW-AS FILL-IN 
     SIZE 104.4 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cOrder AS CHARACTER FORMAT "X(8)":U 
     LABEL "Order" 
     VIEW-AS FILL-IN 
     SIZE 20.4 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cTableName AS CHARACTER FORMAT "X(20)":U 
     LABEL "Codes Table" 
     VIEW-AS FILL-IN 
     SIZE 28 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LL_Protected AS LOGICAL INITIAL no 
     LABEL "Protected" 
     VIEW-AS TOGGLE-BOX
     SIZE 14.6 BY .81
     FGCOLOR 12  NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     cHeader AT ROW 1.86 COL 18.2 NO-LABEL
     cLabel AT ROW 4.67 COL 16 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     CB_Type AT ROW 5.71 COL 16 COLON-ALIGNED
     cTableName AT ROW 5.71 COL 54.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     CB_TblType AT ROW 5.71 COL 100 COLON-ALIGNED
     cOrder AT ROW 6.76 COL 16 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     cFormat AT ROW 6.76 COL 54.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LL_Protected AT ROW 6.95 COL 102.2
     cCodes AT ROW 7.86 COL 18.2 NO-LABEL
     cValues AT ROW 10.38 COL 18.2 NO-LABEL
     cHelp AT ROW 12.91 COL 18.2 NO-LABEL
     cWordIndex AT ROW 16.86 COL 18.2 NO-LABEL
     B_OK AT ROW 18.48 COL 108.6
     B_Cancel AT ROW 19.67 COL 108.6
     cCode AT ROW 1.1 COL 16 COLON-ALIGNED
     "Help:" VIEW-AS TEXT
          SIZE 5.2 BY .62 AT ROW 13 COL 12.2
     "Codes:" VIEW-AS TEXT
          SIZE 7 BY .62 AT ROW 7.91 COL 10.6
     "Values:" VIEW-AS TEXT
          SIZE 7.6 BY .62 AT ROW 10.43 COL 10
     "W-Index:" VIEW-AS TEXT
          SIZE 8.8 BY .62 AT ROW 16.95 COL 8.8
     SPACE(105.59) SKIP(3.42)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Medical Parameter Setup..."
         DEFAULT-BUTTON B_OK CANCEL-BUTTON B_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Dialog-Box
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR COMBO-BOX CB_TblType IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cCode IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR EDITOR cCodes IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN cFormat IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR EDITOR cHelp IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN cLabel IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN cOrder IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN cTableName IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR EDITOR cValues IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR EDITOR cWordIndex IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_Protected IN FRAME MAIN-FRAME
   2                                                                    */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Medical Parameter Setup... */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel MAIN-FRAME
ON CHOOSE OF B_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
   LL_Error = YES.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK MAIN-FRAME
ON CHOOSE OF B_OK IN FRAME MAIN-FRAME /* Save */
DO:
   RUN ValidateForm.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   FIND CURRENT CODES EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE CODES THEN DO:
      ASSIGN {&LIST-2}.
      ASSIGN CODES.Eng_Full = cLabel + (IF cType = "Hdr"
                                           THEN ""
                                           ELSE ("=" + (IF cValues <> "" 
                                                           THEN (cCodes + "|" + cValues)
                                                           ELSE cCodes)
                                                )
                                       )
             CODES.Eng_Short = cType
             CODES.Frn_Short = (IF cTableName <> "" 
                                   THEN (cTableName + "|" + cTblType)
                                   ELSE "")
             CODES.Arb_Full = cHelp
             CODES.Arb_Short = cFormat
             CODES.Protected = LL_Protected
             CODES.Code_Status = (IF cType = "Hdr" THEN NO ELSE YES)
             CODES.Repl_With = cOrder
             CODES.WordIndex = cWordIndex.
      FIND CURRENT CODES EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_TblType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_TblType MAIN-FRAME
ON VALUE-CHANGED OF CB_TblType IN FRAME MAIN-FRAME /* Element Type */
DO:
   ASSIGN CB_Type
          cTblType = SUBSTR(CB_TblType:SCREEN-VALUE,1,3).
   IF CODES.Arb_Short = "" THEN DO:
      CASE cTblType:
           WHEN "Int" THEN ASSIGN cFormat = ">>>,>>>,>>9".
           WHEN "Dec" THEN ASSIGN cFormat = ">>>,>>9,>>9.99".
           WHEN "Char" THEN ASSIGN cFormat = "X(8)".
           WHEN "Log" THEN ASSIGN cFormat = "yes/no".
           WHEN "Dat" THEN ASSIGN cFormat = "99/99/9999".
      END CASE.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Type MAIN-FRAME
ON VALUE-CHANGED OF CB_Type IN FRAME MAIN-FRAME /* Type */
DO:
   ASSIGN CB_Type
          cType = SUBSTR(CB_Type:SCREEN-VALUE,1,3).
   IF CODES.Arb_Short = "" THEN DO:
      CASE cType:
           WHEN "Int" THEN ASSIGN cFormat = ">>>,>>>,>>9"
                                  cTblType = "".
           WHEN "Dec" THEN ASSIGN cFormat = ">>>,>>9,>>9.99"
                                  cTblType = "".
           WHEN "Char" THEN ASSIGN cFormat = "X(8)"
                                   cTblType = "".
           WHEN "Log" THEN ASSIGN cFormat = "yes/no"
                                  cTblType = "".
           WHEN "Dat" THEN ASSIGN cFormat = "99/99/9999"
                                  cTblType = "".
           WHEN "CyT" THEN ASSIGN cFormat = ">>>9.9999<<<<"
                                  cTblType = "".
           WHEN "Tbl" THEN ASSIGN cFormat = "99/99/9999"
                                  cTblType = "".
      END CASE.
   END.
   IF cType = "Tbl" OR
      cType = "Ary" THEN DO:
      ENABLE cTableName CB_TblType WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      ASSIGN cTableName = ""
             CB_TblType = "".
      DISPLAY cTableName CB_TblType WITH FRAME MAIN-FRAME.
      DISABLE cTableName CB_TblType WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN SetFrame.
   RUN enable_UI.
   APPLY "VALUE-CHANGED" TO CB_Type.
   WAIT-FOR CHOOSE OF B_OK
         OR CHOOSE OF B_Cancel.
END.
RUN disable_UI.
IF LL_Error THEN RETURN "ERROR".

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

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
  DISPLAY cHeader cLabel CB_Type cTableName CB_TblType cOrder cFormat 
          LL_Protected cCodes cValues cHelp cWordIndex cCode 
      WITH FRAME MAIN-FRAME.
  ENABLE cHeader cLabel CB_Type cOrder cFormat LL_Protected cCodes cValues 
         cHelp cWordIndex B_OK B_Cancel 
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
DEF VAR cVal AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   IF AVAILABLE CODES THEN DO:
      ASSIGN cLabel = ENTRY(1,CODES.Eng_Full,"=")
             cHeader = (IF CODES.Arb_Full = ""
                           THEN cLabel
                           ELSE cLabel + chr(10) + chr(10) + CODES.Arb_Full)
             cTableName = ENTRY(1,CODES.Frn_Short,"|")
             cTblType = ""
             cCode = CODES.CODE
             cHelp = CODES.Arb_Full
             cFormat = CODES.Arb_Short
             cType = CODES.Eng_Short
             cOrder = CODES.Repl_With
             cWordIndex = CODES.WordIndex
             LL_Protected = CODES.Protected
             cVal  = (IF cType <> "Hdr" 
                         THEN ENTRY(2,CODES.Eng_Full,"=")
                         ELSE "")
             cCodes  = ENTRY(1,cVal,"|").
      IF LOOKUP(cType, "CyT,Tbl,Ary") > 0 THEN DO:
         cTblType = ENTRY(2,CODES.Frn_Short,"|").
      END.
      IF NUM-ENTRIES(cVal,"|") > 1 THEN DO:
         ASSIGN cValues = ENTRY(2,cVal,"|").
      END.
      CASE cType:
           WHEN "Chr" THEN CB_Type = "Chr - Character".
           WHEN "Int" THEN CB_Type = "Int - Integer".
           WHEN "Dec" THEN CB_Type = "Dec - Decimal".
           WHEN "Log" THEN CB_Type = "Log - Logical".
           WHEN "Dat" THEN CB_Type = "Dat - Date".
           WHEN "Ary" THEN CB_Type = "Ary - Array".
           WHEN "Tbl" THEN CB_Type = "Tbl - Table".
           WHEN "CyT" THEN CB_Type = "Cyt - CY Rates".
      END CASE.
      CASE cTblType:
           WHEN "Chr" THEN CB_TblType = "Chr - Character".
           WHEN "Int" THEN CB_TblType = "Int - Integer".
           WHEN "Dec" THEN CB_TblType = "Dec - Decimal".
           WHEN "Log" THEN CB_TblType = "Log - Logical".
           WHEN "Dat" THEN CB_TblType = "Dat - Date".
           WHEN ""    THEN CB_TblType = "".
      END CASE.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateForm MAIN-FRAME 
PROCEDURE ValidateForm :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR iCodes AS INT NO-UNDO.
DEF VAR iValues AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN {&LIST-2}.
   ASSIGN iCodes = NUM-ENTRIES(cCodes)
          iValues = NUM-ENTRIES(cValues).
   IF iCodes > 1 THEN DO:
      IF iCodes <> iValues THEN DO:
         MESSAGE "#Codes do NOT Match #Values!" SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
   END.
   ELSE DO:
      IF LOOKUP(cType, "CyT,Tbl,Ary") = 0 AND 
         cValues <> "" THEN DO:
         MESSAGE "Values Should Not Apply for entered Type!" SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
   END.
   IF cType = "Ary" AND
      (cTableName <> "$A:" + TRIM(STRING(iCodes)) AND 
       cTableName <> "$M:" + TRIM(STRING(iCodes))) THEN DO:
      MESSAGE "#Codes and # Values Should be Reflected in Codes Table" SKIP(1)
              "With the Format: $A:n or $M:n with (n) is the #Elements!" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF cType = "Hdr" AND
      (cCodes <> "" OR
       cValues <> "" OR
       cFormat <> "") THEN DO:
       MESSAGE "Header Type must have Codes,Values and Format as EMPTY!" SKIP(1)
           VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
   END.
   IF LOOKUP(cType, "Tbl,Ary") > 0 AND 
      (cTableName = "" OR 
       cTblType = "") THEN DO:
       MESSAGE "Missing Codes Table and/or Element Type!" SKIP(1)
           VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
   END.
   IF cLabel = "" THEN DO:
       MESSAGE "Label is Mandatory!" SKIP(1)
           VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
   END.
   IF cOrder = "" THEN DO:
       MESSAGE "Order is Mandatory!" SKIP(1)
           VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

