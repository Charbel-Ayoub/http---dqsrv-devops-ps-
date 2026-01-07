&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-AGTPRCOM FOR AGTPRCOM.
DEFINE TEMP-TABLE T-AGTPRCOM NO-UNDO LIKE AGTPRCOM.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\AgtPrCom.W.w
  Description: Agent's Commissions / Product
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}
{incl\GetProg.i}

&SCOPED-DEFINE MODULE-NAME      "AGTPRCOM"
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT PARAMETER  P_AgtCode AS CHAR NO-UNDO.
&ELSE
DEF VAR P_AgtCode  AS CHAR                NO-UNDO.
FIND FIRST AGENTS WHERE AGENTS.AgtGroup = YES NO-LOCK NO-ERROR.
P_AgtCode = AGENTS.Agt_Code.
{incl\UIBisRun.i}
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work     AS CHAR NO-UNDO.
DEF VAR LC_Focus    AS CHAR NO-UNDO.
DEF VAR LI_Work     AS INT  NO-UNDO.
DEF VAR LL_Work     AS LOG  NO-UNDO.
DEF VAR LD_Work     AS DEC  NO-UNDO.
DEF VAR LD_Date     AS DATE NO-UNDO.
DEF VAR LL_Stopped  AS LOG  NO-UNDO.
DEF VAR LL_Running  AS LOG  NO-UNDO.
DEF VAR LL_CanEdit  AS LOG  NO-UNDO.
DEF VAR cAgtCode    AS CHAR NO-UNDO.
DEF VAR rRecID      AS RECID NO-UNDO.
DEF VAR dSavedDate  AS DATE NO-UNDO.
DEF VAR cCopyAgt    AS CHAR NO-UNDO INIT "".

DEF STREAM R-STREAM.
DEF BUFFER BT-AGTPRCOM FOR T-AGTPRCOM.

DEF TEMP-TABLE T-DATES NO-UNDO
    FIELD Effective LIKE AGTPRCOM.Effective
    INDEX T-DATES Effective DESCENDING.

/* DEFINE TEMP-TABLES HERE 
DEF TEMP-TABLE T-TableName NO-UNDO
    FIELD 
    INDEX T-TableName .
*/

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME CHILD-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES AGTPRCOM PRODUCT B-AGTPRCOM T-DATES

/* Definitions for BROWSE CHILD-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-CHILD-BRW AGTPRCOM.Product PRODUCT.Prod_Desc ~
AGTPRCOM.Com_Type AGTPRCOM.ComRate ~
(IF AGTPRCOM.StatusCode = "C" THEN "Cancelled" ELSE "") 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CHILD-BRW AGTPRCOM.Com_Type ~
AGTPRCOM.ComRate 
&Scoped-define ENABLED-TABLES-IN-QUERY-CHILD-BRW AGTPRCOM
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-CHILD-BRW AGTPRCOM
&Scoped-define QUERY-STRING-CHILD-BRW FOR EACH AGTPRCOM ~
      WHERE AGTPRCOM.Agt_Code = pAgtCode ~
 AND AGTPRCOM.Effective = T-DATES.Effective NO-LOCK, ~
      EACH PRODUCT OF AGTPRCOM NO-LOCK INDEXED-REPOSITION
&Scoped-define OPEN-QUERY-CHILD-BRW OPEN QUERY CHILD-BRW FOR EACH AGTPRCOM ~
      WHERE AGTPRCOM.Agt_Code = pAgtCode ~
 AND AGTPRCOM.Effective = T-DATES.Effective NO-LOCK, ~
      EACH PRODUCT OF AGTPRCOM NO-LOCK INDEXED-REPOSITION.
&Scoped-define TABLES-IN-QUERY-CHILD-BRW AGTPRCOM PRODUCT
&Scoped-define FIRST-TABLE-IN-QUERY-CHILD-BRW AGTPRCOM
&Scoped-define SECOND-TABLE-IN-QUERY-CHILD-BRW PRODUCT


/* Definitions for BROWSE DATES-BRw                                     */
&Scoped-define FIELDS-IN-QUERY-DATES-BRw B-AGTPRCOM.Effective ~
B-AGTPRCOM.Com_Type B-AGTPRCOM.ComRate ~
(IF B-AGTPRCOM.StatusCode = "C" THEN "Cancelled" ELSE "") 
&Scoped-define ENABLED-FIELDS-IN-QUERY-DATES-BRw B-AGTPRCOM.Effective 
&Scoped-define ENABLED-TABLES-IN-QUERY-DATES-BRw B-AGTPRCOM
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-DATES-BRw B-AGTPRCOM
&Scoped-define QUERY-STRING-DATES-BRw FOR EACH B-AGTPRCOM ~
      WHERE B-AGTPRCOM.Agt_Code = cAgtCode ~
 AND B-AGTPRCOM.Product = AGTPRCOM.Product NO-LOCK INDEXED-REPOSITION
&Scoped-define OPEN-QUERY-DATES-BRw OPEN QUERY DATES-BRw FOR EACH B-AGTPRCOM ~
      WHERE B-AGTPRCOM.Agt_Code = cAgtCode ~
 AND B-AGTPRCOM.Product = AGTPRCOM.Product NO-LOCK INDEXED-REPOSITION.
&Scoped-define TABLES-IN-QUERY-DATES-BRw B-AGTPRCOM
&Scoped-define FIRST-TABLE-IN-QUERY-DATES-BRw B-AGTPRCOM


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW T-DATES.Effective   
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW T-DATES.Effective   
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-BRW T-DATES
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-BRW T-DATES
&Scoped-define SELF-NAME MAIN-BRW
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH T-DATES NO-LOCK INDEXED-REPOSITION
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-DATES NO-LOCK INDEXED-REPOSITION.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-DATES
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-DATES


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS cHdr B_Help B_Done MAIN-BRW CHILD-BRW ~
DATES-BRw cEditor 
&Scoped-Define DISPLAYED-OBJECTS cHdr cEditor 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetAgentName MAIN-FRAME 
FUNCTION GetAgentName RETURNS CHARACTER
  ( pAgent AS CHAR )  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u.bmp":U
     IMAGE-DOWN FILE "icons/new_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/new_h.bmp":U
     LABEL "Add" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Copy 
     IMAGE-UP FILE "icons/copy_u.bmp":U
     IMAGE-DOWN FILE "icons/copy_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/copy_h.bmp":U
     LABEL "Copy" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u.bmp":U
     IMAGE-DOWN FILE "icons/del_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/del_h.bmp":U
     LABEL "Delete" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Disable 
     LABEL "Disable" 
     SIZE 10.4 BY 1.14 TOOLTIP "Disable Commission Record"
     FONT 4.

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
     IMAGE-INSENSITIVE FILE "icons/paste-si.bmp":U
     LABEL "Paste" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE cEditor AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 57 BY 4
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cHdr AS CHARACTER 
     VIEW-AS EDITOR NO-BOX
     SIZE 56.2 BY 2.95
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE RECTANGLE RECT-145
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 43.2 BY 1.62.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY CHILD-BRW FOR 
      AGTPRCOM, 
      PRODUCT SCROLLING.

DEFINE QUERY DATES-BRw FOR 
      B-AGTPRCOM SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      T-DATES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CHILD-BRW MAIN-FRAME _STRUCTURED
  QUERY CHILD-BRW NO-LOCK DISPLAY
      AGTPRCOM.Product FORMAT "X(3)":U
      PRODUCT.Prod_Desc COLUMN-LABEL " Product Description" FORMAT "X(45)":U
      AGTPRCOM.Com_Type COLUMN-LABEL "Type" FORMAT "X(1)":U WIDTH 5
            COLUMN-FGCOLOR 9 COLUMN-BGCOLOR 15 COLUMN-FONT 8 LABEL-FGCOLOR 9 LABEL-BGCOLOR 15 LABEL-FONT 4
      AGTPRCOM.ComRate COLUMN-LABEL " Com %" FORMAT ">>9.99":U
            WIDTH 9.4 COLUMN-FGCOLOR 12 COLUMN-FONT 8
      (IF AGTPRCOM.StatusCode = "C" THEN "Cancelled" ELSE "") COLUMN-LABEL " Status" FORMAT "X(10)":U
            WIDTH 9.2
  ENABLE
      AGTPRCOM.Com_Type
      AGTPRCOM.ComRate
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 83.6 BY 8.29
         BGCOLOR 15 FGCOLOR 1 FONT 4 EXPANDABLE.

DEFINE BROWSE DATES-BRw
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS DATES-BRw MAIN-FRAME _STRUCTURED
  QUERY DATES-BRw NO-LOCK DISPLAY
      B-AGTPRCOM.Effective FORMAT "99/99/9999":U WIDTH 13.4
      B-AGTPRCOM.Com_Type COLUMN-LABEL "Type" FORMAT "X(1)":U WIDTH 5
            COLUMN-FGCOLOR 9 COLUMN-FONT 8 LABEL-FGCOLOR 9 LABEL-BGCOLOR 15
      B-AGTPRCOM.ComRate COLUMN-LABEL " Com %" FORMAT ">>9.99":U
            WIDTH 9.2 COLUMN-FGCOLOR 12 COLUMN-FONT 8
      (IF B-AGTPRCOM.StatusCode = "C" THEN "Cancelled" ELSE "") COLUMN-LABEL "Status" FORMAT "X(10)":U
            WIDTH 9.4
  ENABLE
      B-AGTPRCOM.Effective
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 43.8 BY 4.14
         BGCOLOR 8 FGCOLOR 1 FONT 4 EXPANDABLE.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _FREEFORM
  QUERY MAIN-BRW NO-LOCK DISPLAY
      T-DATES.Effective COLUMN-LABEL "Effective" FORMAT "99/99/9999":U WIDTH 14
            COLUMN-FONT 8
   ENABLE
      T-DATES.Effective
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 17.2 BY 8.29
         FGCOLOR 1 FONT 4 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     cHdr AT ROW 1.14 COL 2.2 NO-LABEL
     B_Add AT ROW 1.38 COL 60.6
     B_Delete AT ROW 1.38 COL 66.4
     B_Copy AT ROW 1.38 COL 74
     B_Paste AT ROW 1.38 COL 80
     B_Help AT ROW 1.38 COL 90.8
     B_Done AT ROW 1.38 COL 96.8
     B_Disable AT ROW 3.1 COL 92.6
     MAIN-BRW AT ROW 4.33 COL 1.6
     CHILD-BRW AT ROW 4.33 COL 19.4
     DATES-BRw AT ROW 12.71 COL 59.2
     cEditor AT ROW 12.76 COL 1.8 NO-LABEL
     RECT-145 AT ROW 1.19 COL 59.8
     "Type: (Empty)=Net, 1=Net+Charges, 2=Net+Charges+Cost, 3=Gross Premium" VIEW-AS TEXT
          SIZE 74.2 BY .62 AT ROW 17.05 COL 1.2
          FGCOLOR 9 
     SPACE(28.59) SKIP(0.27)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Agent Commissions / Product...".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-AGTPRCOM B "?" ? ims AGTPRCOM
      TABLE: T-AGTPRCOM T "?" NO-UNDO ims AGTPRCOM
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW B_Disable MAIN-FRAME */
/* BROWSE-TAB CHILD-BRW MAIN-BRW MAIN-FRAME */
/* BROWSE-TAB DATES-BRw CHILD-BRW MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON B_Add IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Copy IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Delete IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Disable IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Paste IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       cEditor:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

ASSIGN 
       cHdr:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR RECTANGLE RECT-145 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CHILD-BRW
/* Query rebuild information for BROWSE CHILD-BRW
     _TblList          = "ims.AGTPRCOM,ims.PRODUCT OF ims.AGTPRCOM"
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _Where[1]         = "AGTPRCOM.Agt_Code = pAgtCode
 AND AGTPRCOM.Effective = T-DATES.Effective"
     _FldNameList[1]   = ims.AGTPRCOM.Product
     _FldNameList[2]   > ims.PRODUCT.Prod_Desc
"PRODUCT.Prod_Desc" " Product Description" "X(45)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.AGTPRCOM.Com_Type
"AGTPRCOM.Com_Type" "Type" ? "character" 15 9 8 15 9 4 yes ? no no "5" yes no no "U" "" ""
     _FldNameList[4]   > ims.AGTPRCOM.ComRate
"AGTPRCOM.ComRate" " Com %" ? "decimal" ? 12 8 ? ? ? yes ? no no "9.4" yes no no "U" "" ""
     _FldNameList[5]   > "_<CALC>"
"(IF AGTPRCOM.StatusCode = ""C"" THEN ""Cancelled"" ELSE """")" " Status" "X(10)" ? ? ? ? ? ? ? no ? no no "9.2" yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE CHILD-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE DATES-BRw
/* Query rebuild information for BROWSE DATES-BRw
     _TblList          = "B-AGTPRCOM"
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _Where[1]         = "B-AGTPRCOM.Agt_Code = cAgtCode
 AND B-AGTPRCOM.Product = AGTPRCOM.Product"
     _FldNameList[1]   > Temp-Tables.B-AGTPRCOM.Effective
"B-AGTPRCOM.Effective" ? ? "date" ? ? ? ? ? ? yes ? no no "13.4" yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.B-AGTPRCOM.Com_Type
"B-AGTPRCOM.Com_Type" "Type" ? "character" ? 9 8 15 9 ? no ? no no "5" yes no no "U" "" ""
     _FldNameList[3]   > Temp-Tables.B-AGTPRCOM.ComRate
"B-AGTPRCOM.ComRate" " Com %" ? "decimal" ? 12 8 ? ? ? no ? no no "9.2" yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"(IF B-AGTPRCOM.StatusCode = ""C"" THEN ""Cancelled"" ELSE """")" "Status" "X(10)" ? ? ? ? ? ? ? no ? no no "9.4" yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE DATES-BRw */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-DATES NO-LOCK INDEXED-REPOSITION.
     _END_FREEFORM
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Agent Commissions / Product... */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-FRAME
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
   CASE LC_Focus:
        WHEN "M" THEN RUN AddContract.
        WHEN "C" THEN RUN AddProduct.
   END CASE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Copy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Copy MAIN-FRAME
ON CHOOSE OF B_Copy IN FRAME MAIN-FRAME /* Copy */
DO:
   RUN CopyDate.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-FRAME
ON CHOOSE OF B_Delete IN FRAME MAIN-FRAME /* Delete */
DO:
   IF LC_Focus = "M" THEN DO: 
      RUN DeleteContract.
   END.
   ELSE DO:
      RUN DeleteProduct.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Disable
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Disable MAIN-FRAME
ON CHOOSE OF B_Disable IN FRAME MAIN-FRAME /* Disable */
DO:
   RUN DisableProduct.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-FRAME
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Done */
DO:
   IF LL_Running THEN RETURN NO-APPLY.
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
ON CHOOSE OF B_Paste IN FRAME MAIN-FRAME /* Paste */
DO:
   RUN PasteDate.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cEditor
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cEditor MAIN-FRAME
ON LEAVE OF cEditor IN FRAME MAIN-FRAME
DO:
   IF LL_CanEdit THEN DO:
      IF cEditor:SCREEN-VALUE <> AGTPRCOM.Notes THEN DO:
          FIND B-AGTPRCOM WHERE RECID(B-AGTPRCOM) = RECID(AGTPRCOM) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
          IF AVAILABLE B-AGTPRCOM THEN DO:
             ASSIGN B-AGTPRCOM.Notes = cEditor:SCREEN-VALUE.
             FIND B-AGTPRCOM WHERE RECID(B-AGTPRCOM) = RECID(AGTPRCOM) NO-LOCK NO-ERROR.
          END.
      END.
   END.
   ELSE DO:
      cEditor:SCREEN-VALUE = AGTPRCOM.Notes.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CHILD-BRW
&Scoped-define SELF-NAME CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-FRAME
ON ENTRY OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   LC_Focus = "C".
   DISABLE B_Copy B_Paste WITH FRAME MAIN-FRAME.
   RUN OVC-CHILD-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF LL_CanEdit AND
      AVAILABLE AGTPRCOM THEN DO:
      ASSIGN AGTPRCOM.Com_Type:READ-ONLY IN BROWSE CHILD-BRW = NO
             AGTPRCOM.ComRate:READ-ONLY IN BROWSE CHILD-BRW = NO.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-FRAME
ON VALUE-CHANGED OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
    RUN OVC-CHILD-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME DATES-BRw
&Scoped-define SELF-NAME DATES-BRw
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DATES-BRw MAIN-FRAME
ON ENTRY OF DATES-BRw IN FRAME MAIN-FRAME
DO:
   LC_Focus = "D".
   DISABLE B_Add B_Delete B_Copy B_Paste B_DIsable WITH FRAME MAIN-FRAME.
   RUN OVC-DATES-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DATES-BRw MAIN-FRAME
ON ROW-DISPLAY OF DATES-BRw IN FRAME MAIN-FRAME
DO:
  IF AVAILABLE B-AGTPRCOM THEN DO:
     IF B-AGTPRCOM.Effective = T-DATES.Effective THEN DO:
        ASSIGN B-AGTPRCOM.Effective:BGCOLOR IN BROWSE DATES-BRW = 14
               B-AGTPRCOM.Com_Type:BGCOLOR IN BROWSE DATES-BRW = 14
               B-AGTPRCOM.ComRate:BGCOLOR IN BROWSE DATES-BRW = 14.
     END.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DATES-BRw MAIN-FRAME
ON VALUE-CHANGED OF DATES-BRw IN FRAME MAIN-FRAME
DO:
    RUN OVC-DATES-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Focus = "M"
          B_Disable:SENSITIVE = NO.
   RUN OVC-MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
    RUN OVC-MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CHILD-BRW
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
   IF SEARCH(GC_DIR + "AgtPrcom.D") <> ? THEN DO:
      INPUT FROM VALUE(GC_DIR + "AgtPrcom.D").
      FOR EACH T-AGTPRCOM:
         DELETE T-AGTPRCOM.
      END.
      REPEAT:
          CREATE T-AGTPRCOM.
          IMPORT T-AGTPRCOM.
      END.
      INPUT CLOSE.
      FOR EACH T-AGTPRCOM:
          T-AGTPRCOM.AGT_CODE = P_AgtCode.
      END.
      INPUT FROM VALUE(GC_DIR + "AgtDate.D").
      IMPORT dSavedDate cCopyAgt.
      INPUT CLOSE.
   END.
   RUN SetFrame.
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   RUN enable_UI.
   APPLY "ENTRY" TO MAIN-BRW.
   WAIT-FOR CHOOSE OF B_Done.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddContract MAIN-FRAME 
PROCEDURE AddContract :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR dDate AS DATE NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   RUN util\InpDate.w ("Effective Date", 
                       "Agent's Contract Date...",
                       "99/99/9999",
                       "Enter the Effective Date of the Agent's Contract when Commission Rates you add under it will take Effect.",
                       INPUT-OUTPUT dDate).
   IF RETURN-VALUE <> "" THEN RETURN "ERROR".
   IF dDate = ? THEN DO:
      MESSAGE "Effective Date Cannot be Unknown!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   LC_Work = ENTRY(1, LC_Work).
   FIND T-DATES WHERE T-DATES.Effective = dDate NO-LOCK NO-ERROR.
   IF AVAILABLE T-DATES THEN DO:
      MESSAGE "Date:" STRING(dDate,"99/99/9999") "Already Exists!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   CREATE T-DATES.
   ASSIGN T-DATES.Effective = dDate
          rRecID = RECID(T-DATES).
   OPEN QUERY MAIN-FRW FOR EACH T-DATES.
   REPOSITION MAIN-BRW TO RECID rRecID NO-ERROR.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddProduct MAIN-FRAME 
PROCEDURE AddProduct :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN HELP\Product.w (NO, INPUT-OUTPUT LC_Work).
   IF LC_Work = "" THEN RETURN "ERROR".
   LC_Work = ENTRY(1, LC_Work).
   FIND B-AGTPRCOM WHERE B-AGTPRCOM.Agt_Code = cAgtCode
                     AND B-AGTPRCOM.Effective = T-DATES.Effective
                     AND B-AGTPRCOM.Product = LC_Work NO-LOCK NO-ERROR.
   IF AVAILABLE B-AGTPRCOM THEN DO:
      MESSAGE "Product:" LC_Work "Already Exists in Selected Date!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   CREATE B-AGTPRCOM.
   ASSIGN B-AGTPRCOM.Agt_Code = cAgtCode
          B-AGTPRCOM.Effective = T-DATES.Effective
          B-AGTPRCOM.Product   = LC_Work
          B-AGTPRCOM.Com_Type = ""
          B-AGTPRCOM.ComRate  = 0
          B-AGTPRCOM.StatusCode = ""
          rRecID = RECID(B-AGTPRCOM).
   RUN OpenChildBrowse.
   REPOSITION CHILD-BRW TO RECID rRecID NO-ERROR.
   APPLY "ENTRY" TO CHILD-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CopyDate MAIN-FRAME 
PROCEDURE CopyDate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FOR EACH T-AGTPRCOM:
       DELETE T-AGTPRCOM.
   END.
   OUTPUT TO VALUE(GC_DIR + "AgtPrcom.D").
   FOR EACH B-AGTPRCOM WHERE B-AGTPRCOM.Agt_Code =  cAgtCode
                         AND B-AGTPRCOM.Effective = T-DATES.Effective NO-LOCK:
       CREATE T-AGTPRCOM.
       BUFFER-COPY B-AGTPRCOM
                TO T-AGTPRCOM.
       EXPORT T-AGTPRCOM.
   END.
   OUTPUT CLOSE.
   OUTPUT TO VALUE(GC_DIR + "AgtDate.D").
   EXPORT T-DATES.Effective T-AGTPRCOM.AGT_CODE .
   OUTPUT CLOSE.
   dSavedDate = T-DATES.Effective.
   APPLY "ENTRY" TO MAIN-BRW.
   MESSAGE "Product Rates of Date:" STRING(T-DATES.Effective,"99/99/9999") SKIP(1)
           "were Copied to the Clipboard." SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DeleteContract MAIN-FRAME 
PROCEDURE DeleteContract :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR dDate AS DATE NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    ASSIGN dDate = T-DATES.Effective
           rRecID = ?.
    FIND FIRST T-DATES WHERE T-DATES.Effective > dDate NO-LOCK NO-ERROR.
    IF NOT AVAILABLE T-DATES THEN DO:
       FIND LAST T-DATES WHERE T-DATES.Effective < dDate NO-LOCK NO-ERROR.
       IF AVAILABLE T-DATES THEN DO:
          rRecid = RECID(T-DATES).
       END.
    END.
    ELSE DO:
       rRecid = RECID(T-DATES).
    END.
    FIND CURRENT T-DATES EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF NOT AVAILABLE T-DATES THEN RETURN "CANNOT-DELETE-SATE".
    DELETE T-DATES.
    OPEN QUERY MAIN-BRW FOR EACH T-DATES.
    IF rRecid <> ? THEN DO:
       REPOSITION MAIN-BRW TO RECID rRecID NO-ERROR.
    END.
    APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DeleteProduct MAIN-FRAME 
PROCEDURE DeleteProduct :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    IF CAN-FIND (FIRST B-AGTPRCOM WHERE B-AGTPRCOM.Agt_Code = cAgtCode
                                    AND B-AGTPRCOM.Product = AGTPRCOM.Product
                                    AND B-AGTPRCOM.Effective > T-DATES.Effective NO-LOCK) THEN DO:
       MESSAGE "Selected Product Commission is NOT the MOST RECENT!" SKIP(1)
               "Delete is Not Possible. However You may Still" SKIP
               "be able to DISABLE the Product Commission." SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
    END.
    LL_Work = NO.
    MESSAGE "Sure you want to Delete the Selected" SKIP
            "Product (" AGTPRCOM.Product ") Commission Record?" SKIP(1)
       VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
      TITLE "Copying Rates..."
     UPDATE LL_Work.
    IF NOT LL_Work THEN RETURN NO-APPLY.

    rRecID = ?.
    FIND FIRST B-AGTPRCOM WHERE B-AGTPRCOM.Agt_Code = cAgtCode
                            AND B-AGTPRCOM.Effective = T-DATES.Effective
                            AND B-AGTPRCOM.Product > AGTPRCOM.Product NO-LOCK NO-ERROR.
    IF NOT AVAILABLE B-AGTPRCOM THEN DO:
       FIND LAST B-AGTPRCOM WHERE B-AGTPRCOM.Agt_Code = cAgtCode
                              AND B-AGTPRCOM.Effective = T-DATES.Effective
                              AND B-AGTPRCOM.Product < AGTPRCOM.Product NO-LOCK NO-ERROR.
       IF AVAILABLE B-AGTPRCOM THEN DO:
          rRecid = RECID(B-AGTPRCOM).
       END.
    END.
    ELSE DO:
       rRecid = RECID(B-AGTPRCOM).
    END.
    FIND B-AGTPRCOM WHERE RECID(B-AGTPRCOM) = RECID(AGTPRCOM) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF NOT AVAILABLE B-AGTPRCOM THEN RETURN "CANNOT-DELETE".
    DELETE B-AGTPRCOM.
    RUN OpenChildBrowse.
    IF rRecid <> ? THEN DO:
       REPOSITION CHILD-BRW TO RECID rRecID NO-ERROR.
    END.
    APPLY "ENTRY" TO CHILD-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DisableProduct MAIN-FRAME 
PROCEDURE DisableProduct :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LL_Work = NO.
   MESSAGE "Sure you want to" B_Disable:LABEL "the Selected" SKIP
           "Product Commission Record?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   FIND B-AGTPRCOM WHERE RECID(B-AGTPRCOM) = RECID(AGTPRCOM) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE B-AGTPRCOM THEN DO:
      ASSIGN B-AGTPRCOM.StatusCode = (IF B-AGTPRCOM.StatusCode = "" THEN "C" ELSE "").
      FIND B-AGTPRCOM WHERE RECID(B-AGTPRCOM) = RECID(AGTPRCOM) NO-LOCK NO-ERROR.
   END.
   CHILD-BRW:REFRESH().
   RUN OVC-CHILD-BRW.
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
  DISPLAY cHdr cEditor 
      WITH FRAME MAIN-FRAME.
  ENABLE cHdr B_Help B_Done MAIN-BRW CHILD-BRW DATES-BRw cEditor 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenChildBrowse MAIN-FRAME 
PROCEDURE OpenChildBrowse :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   OPEN QUERY CHILD-BRW
          FOR EACH AGTPRCOM WHERE AGTPRCOM.Agt_Code =  cAgtCode
                              AND AGTPRCOM.Effective = T-DATES.Effective NO-LOCK,
              EACH PRODUCT WHERE PRODUCT.Product = AGTPRCOM.Product NO-LOCK.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVC-CHILD-BRW MAIN-FRAME 
PROCEDURE OVC-CHILD-BRW :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    LC_Focus = "C".
    IF AVAILABLE AGTPRCOM THEN DO:
       OPEN QUERY DATES-BRW
              FOR EACH B-AGTPRCOM WHERE B-AGTPRCOM.Agt_Code = cAgtCode
                                    AND B-AGTPRCOM.Product  = AGTPRCOM.Product NO-LOCK.
       DISPLAY DATES-BRW WITH FRAME MAIN-FRAME.
       ENABLE  DATES-BRW WITH FRAME MAIN-FRAME.
       ASSIGN B_Disable:LABEL = (IF AGTPRCOM.StatusCode = ""
                                   THEN "Disable" ELSE "Enable")
              B_Delete:SENSITIVE = LL_CanEdit
              B_Disable:SENSITIVE = LL_CanEdit
              B_Add:SENSITIVE = LL_CanEdit
              cEditor:SCREEN-VALUE = AGTPRCOM.Notes
              cEditor:READ-ONLY = NOT LL_CanEdit
              cEditor:BGCOLOR = 15
              DATES-BRW:TOOLTIP = PRODUCT.Prod_Desc + " Commission Records".
    END.
    ELSE DO:
       ASSIGN B_Add:SENSITIVE = LL_CanEdit
              B_Disable:SENSITIVE = NO
              B_Delete:SENSITIVE = NO
              cEditor:READ-ONLY = NO
              cEditor:SCREEN-VALUE = "".
       HIDE DATES-BRW IN FRAME MAIN-FRAME.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVC-DATES-BRW MAIN-FRAME 
PROCEDURE OVC-DATES-BRW :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    LC_Focus = "D".
    IF AVAILABLE B-AGTPRCOM THEN DO:
        ASSIGN cEditor:SCREEN-VALUE = B-AGTPRCOM.Notes
               cEditor:BGCOLOR = 8
               cEditor:READ-ONLY = NO.

    END.
    ELSE DO:
       cEditor:SCREEN-VALUE = "".
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVC-MAIN-BRW MAIN-FRAME 
PROCEDURE OVC-MAIN-BRW :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    IF AVAILABLE T-DATES THEN DO:
       RUN OpenChildBrowse.
       APPLY "VALUE-CHANGED" TO CHILD-BRW.
       ASSIGN LC_Focus = "M"
              B_Add:SENSITIVE = LL_CanEdit
              B_Copy:SENSITIVE = LL_CanEdit
              B_Disable:SENSITIVE = NO
              cEditor:READ-ONLY = YES
              B_Paste:SENSITIVE = LL_CanEdit AND (T-DATES.Effective <> dSavedDate OR cCopyAgt <> P_AgtCode) AND
                                  CAN-FIND(FIRST T-AGTPRCOM NO-LOCK) 
              B_Delete:SENSITIVE = LL_CanEdit AND
                       NOT CAN-FIND (FIRST AGTPRCOM WHERE AGTPRCOM.Agt_Code = cAgtCode
                                                      AND AGTPRCOM.Effective = T-DATES.Effective NO-LOCK).
    END.
    ELSE DO:
        ASSIGN B_Add:SENSITIVE = LL_CanEdit
               B_Copy:SENSITIVE = NO
               B_Paste:SENSITIVE = NO
               B_Delete:SENSITIVE = NO.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PasteDate MAIN-FRAME 
PROCEDURE PasteDate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LL_Work = NO.
   IF cCopyAgt <> "" THEN
      MESSAGE "Sure you want to Copy Rates of Date:" STRING(dSavedDate, "99/99/9999") "From " cCopyAgt "?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
      TITLE "Copying Rates..."
      UPDATE LL_Work.
   ELSE
      MESSAGE "Sure you want to Copy Rates of Date:" STRING(dSavedDate, "99/99/9999") "?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
      TITLE "Copying Rates..."
      UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   PASTE-BLOCK:
   DO TRANSACTION
      ON ERROR  UNDO PASTE-BLOCK, RETURN "ERROR"
      ON ENDKEY UNDO PASTE-BLOCK, RETURN "ERROR"
      ON STOP   UNDO PASTE-BLOCK, RETURN "ERROR"
      ON QUIT   UNDO PASTE-BLOCK, RETURN "ERROR":
      FOR EACH T-AGTPRCOM NO-LOCK:
          FIND B-AGTPRCOM WHERE B-AGTPRCOM.Agt_Code = T-AGTPRCOM.Agt_Code
                            AND B-AGTPRCOM.Effective = T-DATES.Effective 
                            AND B-AGTPRCOM.Product = T-AGTPRCOM.Product EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
          IF NOT AVAILABLE B-AGTPRCOM THEN DO:
             IF LOCKED B-AGTPRCOM THEN UNDO PASTE-BLOCK, RETURN "ERROR".
             CREATE B-AGTPRCOM.
             ASSIGN B-AGTPRCOM.Agt_Code = T-AGTPRCOM.Agt_Code
                    B-AGTPRCOM.Effective = T-DATES.Effective 
                    B-AGTPRCOM.Product = T-AGTPRCOM.Product.
          END.
          ASSIGN B-AGTPRCOM.Com_Type = T-AGTPRCOM.Com_Type
                 B-AGTPRCOM.ComRate = T-AGTPRCOM.ComRate.
      END.
   END.
   RUN OVC-MAIN-BRW.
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
DEF VAR cName AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   RUN lib\CanDoIt.p ({&MODULE-NAME}, "EDIT", OUTPUT LL_CanEdit).
   ASSIGN cAgtCode = P_AgtCode.
   RUN lib\GetAgent.p (cAgtCode, NO, OUTPUT cName).
   IF RETURN-VALUE <> "" THEN RETURN "ERROR".
   FOR EACH AGTPRCOM WHERE AGTPRCOM.Agt_Code = cAgtCode NO-LOCK
       BREAK BY AGTPRCOM.Effective:
       IF FIRST-OF(AGTPRCOM.Effective) THEN DO:
          CREATE T-DATES.
          ASSIGN T-DATES.Effective = AGTPRCOM.Effective.
       END.
   END.
   ASSIGN cHdr = " Commissions / Product of: " + CHR(10) +
                 " " + P_AgtCode + " - " + cName
          AGTPRCOM.Com_Type:READ-ONLY IN BROWSE CHILD-BRW = YES
          AGTPRCOM.ComRate:READ-ONLY IN BROWSE CHILD-BRW = YES
          T-DATES.Effective:READ-ONLY IN BROWSE MAIN-BRW = YES
          B-AGTPRCOM.Effective:READ-ONLY IN BROWSE DATES-BRW = YES.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE StopProcess MAIN-FRAME 
PROCEDURE StopProcess :
DO WITH FRAME MAIN-FRAME:
   LL_Stopped = no.
   MESSAGE "ATTENTION" GC_UserID + "," SKIP(1)
           "This will STOP the Process and" SKIP
           "  Delete All Extracted Data." SKIP(1)
           "Sure you want to Stop this Process?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Stopped.
    IF LL_Stopped THEN RETURN "ERROR".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetAgentName MAIN-FRAME 
FUNCTION GetAgentName RETURNS CHARACTER
  ( pAgent AS CHAR ) :
/*------------------------------------------------------------------------------
  Purpose:  
    Notes:  
------------------------------------------------------------------------------*/
DEF VAR cAgtName AS CHAR NO-UNDO.
IF pAgent = "" THEN DO:
   cAgtName = "<-- Please Enter Member Agent Code".
END.
ELSE DO:
   IF pAgent = P_AgtCode THEN DO:
      cAgtName = "Cannot be the Agent Group itself!".
   END.
   ELSE DO:
      RUN lib\GetAgent.p (pAgent, NO, OUTPUT cAgtName).
   END.
END.
  RETURN cAgtName.   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

