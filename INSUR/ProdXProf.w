&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE T-PROFESSION NO-UNDO LIKE ims.PROFESSION.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: 
  Description: Dialog Box Template
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}
{incl\GetProg.i}

&SCOPED-DEFINE MODULE-NAME      "PRODXPROF"

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
&ELSE
{incl\UIBisRUN.i}
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work     AS CHAR NO-UNDO.
DEF VAR LI_Work     AS INT  NO-UNDO.
DEF VAR LL_Work     AS LOG  NO-UNDO.
DEF VAR LD_Work     AS DEC  NO-UNDO.
DEF VAR LD_Date     AS DATE NO-UNDO.

DEF VAR i AS INT NO-UNDO.
DEF VAR iNbr AS INT NO-UNDO.
DEF VAR iProf LIKE PROFESSION.Prof_Code NO-UNDO.
DEF VAR cList     AS CHAR NO-UNDO.
DEF VAR cBuffer AS CHAR NO-UNDO.
DEF VAR cBufferName AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES ims.PRODUCT T-PROFESSION

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ims.PRODUCT.Product ~
ims.PRODUCT.Prod_Desc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH ims.PRODUCT ~
      WHERE PRODUCT.Ins_Person = TRUE ~
 AND LOOKUP("BAS", PRODUCT.ProductScope) > 0 NO-LOCK INDEXED-REPOSITION
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH ims.PRODUCT ~
      WHERE PRODUCT.Ins_Person = TRUE ~
 AND LOOKUP("BAS", PRODUCT.ProductScope) > 0 NO-LOCK INDEXED-REPOSITION.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW ims.PRODUCT
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW ims.PRODUCT


/* Definitions for BROWSE PROF-QUERY                                    */
&Scoped-define FIELDS-IN-QUERY-PROF-QUERY T-PROFESSION.Prof_Code ~
T-PROFESSION.Prof_Desc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-PROF-QUERY 
&Scoped-define QUERY-STRING-PROF-QUERY FOR EACH T-PROFESSION NO-LOCK
&Scoped-define OPEN-QUERY-PROF-QUERY OPEN QUERY PROF-QUERY FOR EACH T-PROFESSION NO-LOCK.
&Scoped-define TABLES-IN-QUERY-PROF-QUERY T-PROFESSION
&Scoped-define FIRST-TABLE-IN-QUERY-PROF-QUERY T-PROFESSION


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}~
    ~{&OPEN-QUERY-PROF-QUERY}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS cTitle B_Help B_Done MAIN-BRW PROF-QUERY 
&Scoped-Define DISPLAYED-OBJECTS cTitle 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u.bmp":U
     IMAGE-DOWN FILE "icons/new_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/new_h.bmp":U NO-FOCUS
     LABEL "Add" 
     SIZE 5.6 BY 1.24 TOOLTIP "Select Professions"
     BGCOLOR 8 .

DEFINE BUTTON B_Copy 
     IMAGE-UP FILE "icons/copy_u.bmp":U
     IMAGE-DOWN FILE "icons/copy_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/copy_h.bmp":U NO-FOCUS
     LABEL "Copy" 
     SIZE 5.6 BY 1.24 TOOLTIP "Copy Professions List"
     BGCOLOR 8 .

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Done" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Help 
     IMAGE-UP FILE "icons\help_u":U
     IMAGE-DOWN FILE "icons\help_d":U
     IMAGE-INSENSITIVE FILE "icons\help_h":U
     LABEL "Help" 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Paste 
     IMAGE-UP FILE "icons/paste-su.bmp":U
     IMAGE-DOWN FILE "icons/paste-sd.bmp":U
     IMAGE-INSENSITIVE FILE "icons/paste-si.bmp":U NO-FOCUS
     LABEL "Pase" 
     SIZE 5.6 BY 1.24 TOOLTIP "Paste Professions List"
     BGCOLOR 8 .

DEFINE BUTTON B_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE cTitle AS CHARACTER 
     VIEW-AS EDITOR NO-BOX
     SIZE 50 BY 1.86
     BGCOLOR 12 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE RECTANGLE RECT-145
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 66.8 BY 1.67.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      ims.PRODUCT SCROLLING.

DEFINE QUERY PROF-QUERY FOR 
      T-PROFESSION SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      ims.PRODUCT.Product COLUMN-LABEL " Code" FORMAT "X(3)":U
            WIDTH 8.6
      ims.PRODUCT.Prod_Desc COLUMN-LABEL " Product Description" FORMAT "X(60)":U
            WIDTH 36.2
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 50 BY 6.62 EXPANDABLE TOOLTIP "BancAssurance Products".

DEFINE BROWSE PROF-QUERY
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS PROF-QUERY MAIN-FRAME _STRUCTURED
  QUERY PROF-QUERY NO-LOCK DISPLAY
      T-PROFESSION.Prof_Code COLUMN-LABEL " C o d e" FORMAT ">>>>>9":U
      T-PROFESSION.Prof_Desc COLUMN-LABEL " Excluded Profession" FORMAT "X(50)":U
            WIDTH 54.6 COLUMN-FONT 4 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 67 BY 11.43 ROW-HEIGHT-CHARS .62 EXPANDABLE TOOLTIP "Product Exluded Professions".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_Add AT ROW 1.48 COL 54.4 NO-TAB-STOP 
     B_Copy AT ROW 1.48 COL 60.8 NO-TAB-STOP 
     cTitle AT ROW 1.14 COL 2.2 NO-LABEL NO-TAB-STOP 
     B_Paste AT ROW 1.48 COL 67 NO-TAB-STOP 
     B_Print AT ROW 1.48 COL 101.6
     B_Help AT ROW 1.48 COL 107.6
     B_Done AT ROW 1.48 COL 113.6
     MAIN-BRW AT ROW 3.1 COL 2.2
     PROF-QUERY AT ROW 3.1 COL 52.8 HELP
          "Exluded Professions"
     RECT-145 AT ROW 1.29 COL 53
     SPACE(0.59) SKIP(11.74)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Product Excluded Professions".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: T-PROFESSION T "?" NO-UNDO ims PROFESSION
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW B_Done MAIN-FRAME */
/* BROWSE-TAB PROF-QUERY MAIN-BRW MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON B_Add IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Copy IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Paste IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Print IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       cTitle:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR RECTANGLE RECT-145 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.PRODUCT"
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _Where[1]         = "PRODUCT.Ins_Person = TRUE
 AND LOOKUP(""BAS"", PRODUCT.ProductScope) > 0"
     _FldNameList[1]   > ims.PRODUCT.Product
"Product" " Code" ? "character" ? ? ? ? ? ? no ? no no "8.6" yes no no "U" "" ""
     _FldNameList[2]   > ims.PRODUCT.Prod_Desc
"Prod_Desc" " Product Description" "X(60)" "character" ? ? ? ? ? ? no ? no no "36.2" yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE PROF-QUERY
/* Query rebuild information for BROWSE PROF-QUERY
     _TblList          = "Temp-Tables.T-PROFESSION"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > Temp-Tables.T-PROFESSION.Prof_Code
"T-PROFESSION.Prof_Code" " C o d e" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.T-PROFESSION.Prof_Desc
"T-PROFESSION.Prof_Desc" " Excluded Profession" ? "character" ? ? 4 12 15 ? no ? no no "54.6" yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE PROF-QUERY */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Product Excluded Professions */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-FRAME
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
  IF AVAILABLE CODES THEN DO:
     ASSIGN cList = CODES.Eng_Full.
  END.
  RUN HELP\Prof-Sel.w (NO, INPUT-OUTPUT cList).
  IF cList <> "" THEN DO:
     FIND CODES WHERE CODES.Tbl_Name = "_BAS-PRODXPROF"
                  AND CODES.CODE = PRODUCT.Product EXCLUSIVE-LOCK NO-WAIT NO-ERROR. 
     IF NOT AVAILABLE CODES THEN DO:
        IF LOCKED CODES THEN DO:
           MESSAGE "Record is Currently Locked - Try Later" SKIP(1)
              VIEW-AS ALERT-BOX INFORMATION.
           RETURN NO-APPLY.
        END.
        CREATE CODES.
        ASSIGN CODES.Tbl_Name = "_BAS-PRODXPROF"
               CODES.CODE = PRODUCT.Product.
     END.
     ASSIGN CODES.Eng_Full = cList.
     APPLY "ENTRY" TO MAIN-BRW.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Copy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Copy MAIN-FRAME
ON CHOOSE OF B_Copy IN FRAME MAIN-FRAME /* Copy */
DO:
  IF AVAILABLE CODES AND
     CODES.Eng_Full <> "" THEN DO:
        ASSIGN cBuffer = CODES.Eng_Full
               cBufferName = PRODUCT.Prod_Desc.
  END.
  ELSE DO:
     MESSAGE "Nothing to Copy!" SKIP(1)
        VIEW-AS ALERT-BOX INFORMATION.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help MAIN-FRAME
ON CHOOSE OF B_Help IN FRAME MAIN-FRAME /* Help */
DO:
   RUN CallHelp.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Paste
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Paste MAIN-FRAME
ON CHOOSE OF B_Paste IN FRAME MAIN-FRAME /* Pase */
DO:
  IF cBufferName <> "" THEN DO:
     MESSAGE "Sure you want to Paste Excluded Professions of:" SKIP(1)
             cBufferName SKIP(1)
             "To:" PRODUCT.Prod_Desc "?" SKIP(1)
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
       TITLE "Please Confirm..."
      UPDATE LL_Work.
     IF NOT LL_Work THEN RETURN NO-APPLY.
     FIND CODES WHERE CODES.Tbl_Name = "_BAS-PRODXPROF"
                  AND CODES.CODE = PRODUCT.Product EXCLUSIVE-LOCK NO-WAIT NO-ERROR. 
     IF NOT AVAILABLE CODES THEN DO:
        IF LOCKED CODES THEN DO:
           MESSAGE "Record is Currently Locked - Try Later" SKIP(1)
              VIEW-AS ALERT-BOX INFORMATION.
           RETURN NO-APPLY.
        END.
        CREATE CODES.
        ASSIGN CODES.Tbl_Name = "_BAS-PRODXPROF"
               CODES.CODE = PRODUCT.Product.
     END.
     ASSIGN CODES.Eng_Full = cBuffer.
     APPLY "ENTRY" TO MAIN-BRW.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  APPLY "VALUE-CHANGED" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE PRODUCT THEN DO:
      ASSIGN B_Add:SENSITIVE = YES
             B_Copy:SENSITIVE = YES
             B_Paste:SENSITIVE = YES
             B_Print:SENSITIVE = YES.
      CLOSE QUERY PROF-QUERY.
      FOR EACH T-PROFESSION:
          DELETE T-PROFESSION.
      END.
      FIND CODES WHERE CODES.Tbl_Name = "_BAS-PRODXPROF"
                   AND CODES.CODE = PRODUCT.Product NO-LOCK NO-ERROR.
      IF AVAILABLE CODES THEN DO:
         iNbr = NUM-ENTRIES(CODES.Eng_Full).
         DO i = 1 TO iNbr:
            iProf = INTEGER(ENTRY(i, CODES.Eng_Full)).
            FIND PROFESSION WHERE PROFESSION.Prof_Code = iProf NO-LOCK NO-ERROR.
            IF AVAILABLE PROFESSION THEN DO:
               CREATE T-PROFESSION.
               BUFFER-COPY   PROFESSION
                        TO T-PROFESSION.
            END.
         END.
         OPEN QUERY PROF-QUERY
                FOR EACH T-PROFESSION NO-LOCK.
      END.
   END.
   ELSE DO:
      CLOSE QUERY PROF-QUERY.
      ASSIGN B_Add:SENSITIVE = NO
             B_Copy:SENSITIVE = NO
             B_Paste:SENSITIVE = NO
             B_Print:SENSITIVE = NO.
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
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   RUN enable_UI.
   APPLY "ENTRY" TO MAIN-BRW.
   WAIT-FOR CHOOSE OF B_Done.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CallHelp MAIN-FRAME 
PROCEDURE CallHelp :
DO WITH FRAME MAIN-FRAME:
   IF SELF:PRIVATE-DATA = "NYD" THEN DO:
      MESSAGE "HELP IS NOT YET DEFINED!" SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      RETURN "".
   END.
   RUN help\AppHelp.p (SELF:PRIVATE-DATA).
   APPLY "ENTRY" TO SELF.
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
  DISPLAY cTitle 
      WITH FRAME MAIN-FRAME.
  ENABLE cTitle B_Help B_Done MAIN-BRW PROF-QUERY 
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
   RUN lib\CanDoIt.p ({&MODULE-NAME}, "RUN", OUTPUT LL_Work).
   IF NOT LL_Work THEN DO:
      MESSAGE "You're Not Allowed to Run this Process!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   FIND FIRST SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE SYSENV THEN DO:
      MESSAGE "Could Not Find Company:" GC_CoNo "System Record!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ASSIGN cTitle = "Exclude Professions From BancAssurance Products".
   /*** COMPANY SPECIFIC SETTINGS
   CASE GC_CoDir:
        WHEN "SNA"  THEN iCur = 3.
        WHEN "NISR" THEN iCur = 3.
               OTHERWISE iCur = 3.
   END CASE.
   ***/
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

