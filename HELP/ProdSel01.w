&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\ProdSel01.w
  Description:  Help on Insurance Products (Used to Select Multiple Products)
        Notes:  Used to Select Products of Agencies
------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    PRODUCT
&SCOPED-DEFINE CALLED-BUTTON    ADD
&SCOPED-DEFINE CALL-SEQUENCE    insur\Product.w
&SCOPED-DEFINE MAIN-TABLE       PRODUCT
&SCOPED-DEFINE MAIN-KEY         PRODUCT.Product
&SCOPED-DEFINE MAIN-DESC        PRODUCT.Prod_Desc
&SCOPED-DEFINE WHERE-CLAUSE     
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE SELECTION-LIST   No
&SCOPED-DEFINE CHILD-REC        False

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.                         /* DNC */
    DEF VAR P_NEW    AS LOG  INIT False NO-UNDO.            /* DNC */
    DEF VAR P_RETURN AS CHAR            NO-UNDO.            /* DNC */
&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER P_NEW    AS LOG NO-UNDO.           /* DNC */
    DEF INPUT-OUTPUT PARAMETER P_RETURN AS CHAR.            /* DNC */
&ENDIF

/* TEMPLATE VARIABLES:                                             */

{help\FH-Vars.i}                                            /* DNC */

/* APPLICATION LOCAL VARIABLES:                                    */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME HELP-FRAME
&Scoped-define BROWSE-NAME HELP-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES PRODUCT

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW PRODUCT.Product PRODUCT.Prod_Desc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define QUERY-STRING-HELP-BRW FOR EACH PRODUCT NO-LOCK
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH PRODUCT NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW PRODUCT
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW PRODUCT


/* Definitions for FRAME HELP-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-HELP-FRAME ~
    ~{&OPEN-QUERY-HELP-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS PRODUCT.Ins_Person PRODUCT.Category ~
PRODUCT.Prod_Scod PRODUCT.Long_Term PRODUCT.Group_Pol PRODUCT.Open_Cover 
&Scoped-define ENABLED-TABLES PRODUCT
&Scoped-define FIRST-ENABLED-TABLE PRODUCT
&Scoped-Define ENABLED-OBJECTS B_NEW B_OK B_Cancel B_Help LI_Choice CB_View ~
HELP-BRW B_Not SEL-LIST Bn_SelectAll Bn_Select Bn_RemoveAll Bn_Remove 
&Scoped-Define DISPLAYED-FIELDS PRODUCT.Ins_Person PRODUCT.Category ~
PRODUCT.Prod_Scod PRODUCT.Long_Term PRODUCT.Group_Pol PRODUCT.Open_Cover 
&Scoped-define DISPLAYED-TABLES PRODUCT
&Scoped-define FIRST-DISPLAYED-TABLE PRODUCT
&Scoped-Define DISPLAYED-OBJECTS LI_Choice CB_View SEL-LIST 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 PRODUCT.Ins_Person PRODUCT.Category PRODUCT.Prod_Scod ~
PRODUCT.Long_Term PRODUCT.Group_Pol PRODUCT.Open_Cover 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR HELP-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Remove 
     LABEL "<":L 
     SIZE 6.8 BY 1.24 TOOLTIP "Remove Selected User"
     FONT 4.

DEFINE BUTTON Bn_RemoveAll 
     LABEL "<<":L 
     SIZE 6.8 BY 1.24 TOOLTIP "Remove All Selected Users"
     FONT 4.

DEFINE BUTTON Bn_Select 
     LABEL ">":L 
     SIZE 6.8 BY 1.24 TOOLTIP "Include Selected User"
     FONT 4.

DEFINE BUTTON Bn_SelectAll 
     LABEL ">>":L 
     SIZE 6.8 BY 1.24 TOOLTIP "Include All Users"
     FONT 4.

DEFINE BUTTON B_Cancel AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancl1_u":U
     IMAGE-DOWN FILE "icons/cancl1_d":U
     IMAGE-INSENSITIVE FILE "icons/cancl1_h":U
     LABEL "Cancel":L 
     SIZE 5.6 BY 1.38
     FONT 4.

DEFINE BUTTON B_Help DEFAULT 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38
     FONT 4.

DEFINE BUTTON B_NEW 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.38
     FONT 4.

DEFINE BUTTON B_Not 
     LABEL "Not":L 
     SIZE 6.8 BY 1.24
     FONT 4.

DEFINE BUTTON B_OK DEFAULT 
     IMAGE-UP FILE "icons/ok1_u":U
     IMAGE-DOWN FILE "icons/ok1_d":U
     IMAGE-INSENSITIVE FILE "icons/ok1_h":U
     LABEL "Select":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Return Selected User(s)"
     FONT 4.

DEFINE VARIABLE CB_View AS CHARACTER FORMAT "X(256)":U INITIAL "All Products" 
     LABEL "View" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "All Products","Life","Health","Non-Life","Marine" 
     DROP-DOWN-LIST
     SIZE 25 BY 1 TOOLTIP "Select Products to View"
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Choice AS INTEGER INITIAL 3 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "All Products", 1,
"All Except Selected", 2,
"Selected Products", 3
     SIZE 22.8 BY 2.71
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-28
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 88.2 BY 3.33.

DEFINE VARIABLE SEL-LIST AS CHARACTER 
     VIEW-AS SELECTION-LIST MULTIPLE NO-DRAG SORT SCROLLBAR-VERTICAL 
     SIZE 14.2 BY 10.91 TOOLTIP "Selected Products"
     FGCOLOR 4 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HELP-BRW FOR 
      PRODUCT SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      PRODUCT.Product FORMAT "X(7)":U COLUMN-FONT 4
      PRODUCT.Prod_Desc COLUMN-LABEL "Product Name" FORMAT "X(52)":U
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 64.6 BY 11.38
         BGCOLOR 15 FGCOLOR 1 FONT 4 TOOLTIP "Select Products".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     B_NEW AT ROW 1.24 COL 2.4 HELP
          "Add a New Lot"
     B_OK AT ROW 1.24 COL 8 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.24 COL 13.8
     B_Help AT ROW 1.24 COL 83.8 HELP
          "Help"
     LI_Choice AT ROW 1.52 COL 43.6 HELP
          "All Users,  All users Except List or Only the Selected Userst?" NO-LABEL
     CB_View AT ROW 3.1 COL 8 COLON-ALIGNED
     HELP-BRW AT ROW 4.48 COL 1.8
     B_Not AT ROW 4.57 COL 67.2
     SEL-LIST AT ROW 5.24 COL 74.6 HELP
          "Selected Values" NO-LABEL
     Bn_SelectAll AT ROW 7.91 COL 67.2
     Bn_Select AT ROW 9.24 COL 67.2
     Bn_RemoveAll AT ROW 12.38 COL 67.2
     Bn_Remove AT ROW 13.67 COL 67.2
     PRODUCT.Ins_Person AT ROW 16.33 COL 23.2
          VIEW-AS TOGGLE-BOX
          SIZE 23.6 BY .62
          FGCOLOR 1 FONT 4
     PRODUCT.Category AT ROW 16.38 COL 1.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Life", "L":U,
"Health", "H":U,
"Non-Life", "N":U,
"Marine", "M":U
          SIZE 12.4 BY 2.95
          FGCOLOR 1 FONT 4
     PRODUCT.Prod_Scod AT ROW 16.76 COL 54.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Normal", "N":U,
"Stopped", "S":U,
"External", "X":U
          SIZE 12.2 BY 2.57
          FGCOLOR 1 FONT 4
     PRODUCT.Long_Term AT ROW 17.19 COL 23.2
          VIEW-AS TOGGLE-BOX
          SIZE 17.2 BY .62
          FGCOLOR 1 FONT 4
     PRODUCT.Group_Pol AT ROW 18 COL 23.2
          VIEW-AS TOGGLE-BOX
          SIZE 16.2 BY .62
          FGCOLOR 1 FONT 4
     PRODUCT.Open_Cover AT ROW 18.86 COL 23.2
          VIEW-AS TOGGLE-BOX
          SIZE 15.6 BY .62
          FGCOLOR 1 FONT 4
     RECT-28 AT ROW 1.1 COL 1.8
     "Products" VIEW-AS TEXT
          SIZE 8.8 BY .62 AT ROW 4.57 COL 74.6
          FGCOLOR 4 FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1 SCROLLABLE 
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
  CREATE WINDOW HELP-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Help on Insurance Products"
         COLUMN             = 46.8
         ROW                = 5.05
         HEIGHT             = 18.67
         WIDTH              = 91.6
         MAX-HEIGHT         = 18.67
         MAX-WIDTH          = 103.6
         VIRTUAL-HEIGHT     = 18.67
         VIRTUAL-WIDTH      = 103.6
         RESIZE             = no
         SCROLL-BARS        = no
         STATUS-AREA        = yes
         BGCOLOR            = ?
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = no.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW HELP-WIN
  NOT-VISIBLE,,RUN-PERSISTENT                                           */
/* SETTINGS FOR FRAME HELP-FRAME
   Size-to-Fit                                                          */
/* BROWSE-TAB HELP-BRW CB_View HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "FLD-HLP-S".

ASSIGN 
       B_Not:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR RADIO-SET PRODUCT.Category IN FRAME HELP-FRAME
   1                                                                    */
/* SETTINGS FOR TOGGLE-BOX PRODUCT.Group_Pol IN FRAME HELP-FRAME
   1                                                                    */
/* SETTINGS FOR TOGGLE-BOX PRODUCT.Ins_Person IN FRAME HELP-FRAME
   1                                                                    */
/* SETTINGS FOR TOGGLE-BOX PRODUCT.Long_Term IN FRAME HELP-FRAME
   1                                                                    */
/* SETTINGS FOR TOGGLE-BOX PRODUCT.Open_Cover IN FRAME HELP-FRAME
   1                                                                    */
/* SETTINGS FOR RADIO-SET PRODUCT.Prod_Scod IN FRAME HELP-FRAME
   1                                                                    */
/* SETTINGS FOR RECTANGLE RECT-28 IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.PRODUCT"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.PRODUCT.Product
"PRODUCT.Product" ? "X(7)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.PRODUCT.Prod_Desc
"PRODUCT.Prod_Desc" "Product Name" "X(52)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE HELP-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME HELP-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-FRAME HELP-WIN
ON END-ERROR OF FRAME HELP-FRAME
DO:
  HIDE FRAME HELP-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Remove
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Remove HELP-WIN
ON CHOOSE OF Bn_Remove IN FRAME HELP-FRAME /* < */
DO:
  DEF VAR n       AS INT NO-UNDO.
  DEF VAR i       AS INT NO-UNDO.
  DEF VAR LC_TEXT AS CHAR NO-UNDO.
  LC_TEXT = SEL-LIST:LIST-ITEMS.
  n = SEL-LIST:NUM-ITEMS.
  IF n > 0 THEN DO:
     DO i = n TO 1 By -1:
        IF SEL-LIST:IS-SELECTED(i) THEN
           LL_WORK = SEL-LIST:DELETE(i).
     END.
     LI_Choice = (IF LI_Choice = 1 THEN 3 ELSE LI_Choice).
     DISPLAY SEL-LIST LI_Choice
        WITH FRAME HELP-FRAME.
     APPLY "ENTRY" TO SEL-LIST.
  END. 
  ELSE DO:
    MESSAGE "No Selected Item(s) in List!"
       VIEW-AS ALERT-BOX ERROR 
         IN WINDOW CURRENT-WINDOW. /* ACTIVE-WINDOW.*/
    RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_RemoveAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_RemoveAll HELP-WIN
ON CHOOSE OF Bn_RemoveAll IN FRAME HELP-FRAME /* << */
DO:
   ASSIGN SEL-LIST:LIST-ITEMS = ""
          LI_Choice = (IF LI_Choice = 1 THEN 3 ELSE LI_Choice).
   DISPLAY SEL-LIST
           LI_Choice
      WITH FRAME HELP-FRAME.
   APPLY "ENTRY" TO HELP-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Select
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Select HELP-WIN
ON CHOOSE OF Bn_Select IN FRAME HELP-FRAME /* > */
DO:
  DEF VAR n       AS INT NO-UNDO.
  DEF VAR i       AS INT NO-UNDO.
  DEF VAR LC_TEXT AS CHAR NO-UNDO.
  ASSIGN LC_TEXT = ""
         n = HELP-BRW:NUM-SELECTED-ROWS.
  IF n > 0 THEN DO:
     DO i = 1 TO n:
        IF HELP-BRW:FETCH-SELECTED-ROW(i)     AND
           (SEL-LIST:LOOKUP({&MAIN-KEY}) = 0  AND
            SEL-LIST:LOOKUP("!" + {&MAIN-KEY}) = 0) THEN
           LC_TEXT = LC_TEXT + "," + {&MAIN-KEY}.
     END.
     IF LC_TEXT <> "" THEN
        LL_WORK = SEL-LIST:ADD-LAST(SUBSTR(LC_TEXT,2)).
     DISPLAY SEL-LIST
        WITH FRAME HELP-FRAME.
  END. 
  ELSE DO:
    MESSAGE "No Selected Item(s) in Browse!"
       VIEW-AS ALERT-BOX ERROR 
         IN WINDOW CURRENT-WINDOW. /* ACTIVE-WINDOW.*/
    RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_SelectAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_SelectAll HELP-WIN
ON CHOOSE OF Bn_SelectAll IN FRAME HELP-FRAME /* >> */
DO:
   RUN SelectAll.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel HELP-WIN
ON CHOOSE OF B_Cancel IN FRAME HELP-FRAME /* Cancel */
DO:
  {help\FH-Cancl.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help HELP-WIN
ON CHOOSE OF B_Help IN FRAME HELP-FRAME /* Help */
DO:
  RUN help\AppHelp.p(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_NEW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_NEW HELP-WIN
ON CHOOSE OF B_NEW IN FRAME HELP-FRAME /* Add */
DO:
  {help\FH-New.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Not
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Not HELP-WIN
ON CHOOSE OF B_Not IN FRAME HELP-FRAME /* Not */
DO:
  DEF VAR n       AS INT NO-UNDO.
  DEF VAR i       AS INT NO-UNDO.
  DEF VAR LC_OLD  AS CHAR NO-UNDO.
  DEF VAR LC_TEXT AS CHAR NO-UNDO.
  ASSIGN LC_TEXT = SEL-LIST:LIST-ITEMS
         n = SEL-LIST:NUM-ITEMS.
  IF n > 0 THEN DO:
     LC_TEXT = "".
     DO i = 1 TO n:
        IF SEL-LIST:IS-SELECTED(i) THEN DO:
           ASSIGN LC_WORK = SEL-LIST:ENTRY(i)
                  LC_OLD  = LC_WORK.
           IF SUBSTR(LC_WORK,1,1) = "!" 
           THEN LC_WORK = SUBSTR(LC_WORK,2).
           ELSE LC_WORK = "!" + LC_WORK.
           ASSIGN LC_TEXT = LC_TEXT + "," + LC_WORK.
        END.
        ELSE
           ASSIGN LC_TEXT = LC_TEXT + "," + SEL-LIST:ENTRY(i).
     END.
     ASSIGN SEL-LIST:LIST-ITEMS = SUBSTR(LC_TEXT,2).
     DISPLAY SEL-LIST
        WITH FRAME HELP-FRAME.
     APPLY "ENTRY" TO SEL-LIST.
  END. 
  ELSE DO:
    MESSAGE "No Selected Item(s) to Negate!"
       VIEW-AS ALERT-BOX ERROR 
         IN WINDOW CURRENT-WINDOW. /* ACTIVE-WINDOW.*/
    RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK HELP-WIN
ON CHOOSE OF B_OK IN FRAME HELP-FRAME /* Select */
DO:
   DEF VAR i AS INT NO-UNDO.
   CASE LI_Choice:
        WHEN 1 THEN P_RETURN = "*".
        WHEN 2 THEN DO:
             P_RETURN = "".
             DO i = 1 TO SEL-LIST:NUM-ITEMS:
                P_RETURN = P_RETURN + ",!" + SEL-LIST:ENTRY(i).
             END.
             IF SEL-LIST:LIST-ITEMS <> "" AND
                SEL-LIST:LIST-ITEMS <> ? THEN             
                P_RETURN = SUBSTR(P_RETURN,2) + ",*".
             ELSE
                P_RETURN = "".
         END.
        WHEN 3 THEN P_RETURN = IF SEL-LIST:LIST-ITEMS = ? THEN ""
                                  ELSE SEL-LIST:LIST-ITEMS.
   END CASE.
  &IF DEFINED(UIB_is_Running) NE 0 &THEN
      MESSAGE "RETURNED VALUE IS:" SKIP(1)
              "[" + P_RETURN + "]"
         VIEW-AS ALERT-BOX INFORMATION.
  &ENDIF
  APPLY "GO" TO FRAME HELP-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODUCT.Category
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.Category HELP-WIN
ON VALUE-CHANGED OF PRODUCT.Category IN FRAME HELP-FRAME /* Category */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_View
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_View HELP-WIN
ON VALUE-CHANGED OF CB_View IN FRAME HELP-FRAME /* View */
DO:
   ASSIGN CB_View
          LC_Work = SUBSTR(CB_View,1,1).
   IF LC_Work = "A" THEN DO:
      OPEN QUERY HELP-BRW
             FOR EACH PRODUCT NO-LOCK.
   END.
   ELSE DO:
      OPEN QUERY HELP-BRW
             FOR EACH PRODUCT WHERE PRODUCT.Category = LC_Work NO-LOCK.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODUCT.Group_Pol
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.Group_Pol HELP-WIN
ON VALUE-CHANGED OF PRODUCT.Group_Pol IN FRAME HELP-FRAME /* Group Policy */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME HELP-BRW
&Scoped-define SELF-NAME HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON DEFAULT-ACTION OF HELP-BRW IN FRAME HELP-FRAME
OR ENTER OF HELP-BRW IN FRAME HELP-FRAME
DO:
  {help\FH-DefSl.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON ENTRY OF HELP-BRW IN FRAME HELP-FRAME
DO:
  {help\FH-Entry.i}
  
  IF NOT AVAILABLE {&MAIN-TABLE} THEN
     ASSIGN Bn_Select:SENSITIVE    = no
            Bn_SelectAll:SENSITIVE = no.
  ELSE DO:
     ASSIGN Bn_Select:SENSITIVE    = yes
            Bn_SelectAll:SENSITIVE = yes.  
  END.
  ASSIGN Bn_Remove:SENSITIVE    = no
         Bn_RemoveAll:SENSITIVE = no
         B_Not:SENSITIVE        = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON VALUE-CHANGED OF HELP-BRW IN FRAME HELP-FRAME
DO:
   IF AVAILABLE {&MAIN-TABLE} THEN DO:
      DISPLAY {&LIST-1} WITH FRAME HELP-FRAME.
      ASSIGN Bn_SelectAll:SENSITIVE = yes
             Bn_Select:SENSITIVE = (SEL-LIST:LOOKUP({&MAIN-KEY}) = 0) AND
                                   (SEL-LIST:LOOKUP("!" + {&MAIN-KEY}) = 0).
   END.
   ELSE DO:
      HIDE {&LIST-1} IN FRAME HELP-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODUCT.Ins_Person
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.Ins_Person HELP-WIN
ON VALUE-CHANGED OF PRODUCT.Ins_Person IN FRAME HELP-FRAME /* Personal Insurance? */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Choice
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Choice HELP-WIN
ON ENTRY OF LI_Choice IN FRAME HELP-FRAME
DO:
   ASSIGN Bn_Remove:SENSITIVE = no
          Bn_RemoveAll:SENSITIVE = no
          Bn_Select:SENSITIVE = no
          Bn_SelectAll:SENSITIVE = no
          B_Not:SENSITIVE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Choice HELP-WIN
ON VALUE-CHANGED OF LI_Choice IN FRAME HELP-FRAME
DO:
   ASSIGN LI_Choice
          B_Not:SENSITIVE = (LI_Choice = 5).
   IF LI_Choice = 1 THEN DO WITH FRAME HELP-FRAME:
      ASSIGN CB_View = "All Products".
      DISPLAY CB_View.
      APPLY "VALUE-CHANGED" TO CB_View.
      RUN SelectAll.
   END.
   ELSE DO:
      IF SEL-LIST:NUM-ITEMS > 0 THEN
         ASSIGN LC_WORK = REPLACE(SEL-LIST:LIST-ITEMS, "!", "")
                SEL-LIST:LIST-ITEMS = LC_WORK.
   END.
   DISPLAY SEL-LIST
      WITH FRAME HELP-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODUCT.Long_Term
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.Long_Term HELP-WIN
ON VALUE-CHANGED OF PRODUCT.Long_Term IN FRAME HELP-FRAME /* Long Term */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODUCT.Open_Cover
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.Open_Cover HELP-WIN
ON VALUE-CHANGED OF PRODUCT.Open_Cover IN FRAME HELP-FRAME /* Open Cover */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODUCT.Prod_Scod
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.Prod_Scod HELP-WIN
ON VALUE-CHANGED OF PRODUCT.Prod_Scod IN FRAME HELP-FRAME /* Status */
DO:
  {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-LIST
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-LIST HELP-WIN
ON ENTRY OF SEL-LIST IN FRAME HELP-FRAME
DO:
  ASSIGN Bn_Remove:SENSITIVE    = (SEL-LIST:NUM-ITEMS > 0)
         Bn_RemoveAll:SENSITIVE = (SEL-LIST:NUM-ITEMS > 0)
         Bn_Select:SENSITIVE    = no
         Bn_SelectAll:SENSITIVE = no
         B_Not:SENSITIVE        = (LI_Choice = 5) AND 
                                  (SEL-LIST:NUM-ITEMS > 0).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-LIST HELP-WIN
ON LEFT-MOUSE-DBLCLICK OF SEL-LIST IN FRAME HELP-FRAME
DO:
   APPLY "CHOOSE" TO Bn_Remove.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK HELP-WIN 


/* ***************************  Main Block  *************************** */ 
{help\FH-MainS.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI HELP-WIN  _DEFAULT-DISABLE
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
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
  THEN DELETE WIDGET HELP-WIN.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI HELP-WIN  _DEFAULT-ENABLE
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
  DISPLAY LI_Choice CB_View SEL-LIST 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  IF AVAILABLE PRODUCT THEN 
    DISPLAY PRODUCT.Ins_Person PRODUCT.Category PRODUCT.Prod_Scod 
          PRODUCT.Long_Term PRODUCT.Group_Pol PRODUCT.Open_Cover 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE B_NEW B_OK B_Cancel B_Help LI_Choice CB_View HELP-BRW B_Not SEL-LIST 
         Bn_SelectAll Bn_Select Bn_RemoveAll Bn_Remove PRODUCT.Ins_Person 
         PRODUCT.Category PRODUCT.Prod_Scod PRODUCT.Long_Term PRODUCT.Group_Pol 
         PRODUCT.Open_Cover 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SelectAll HELP-WIN 
PROCEDURE SelectAll :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME HELP-FRAME:
   IF SUBSTR(CB_View,1,1) = "A" THEN DO:
      ASSIGN LC_WORK = "".
      FOR EACH {&MAIN-TABLE} {&WHERE-CLAUSE} NO-LOCK:
          LC_WORK = LC_WORK + "," + {&MAIN-KEY}.
      END.
   END.
   ELSE DO:
      ASSIGN LC_WORK = (IF SEL-LIST:LIST-ITEMS = ? THEN "" ELSE SEL-LIST:LIST-ITEMS).
      FOR EACH PRODUCT WHERE PRODUCT.Category = SUBSTR(CB_View,1,1) NO-LOCK:
          IF LOOKUP(PRODUCT.Product, LC_Work) = 0 THEN
             LC_WORK = LC_WORK + "," + {&MAIN-KEY}.
      END.
   END.
   IF SUBSTR(LC_Work,1,1) = "," THEN
      LC_Work = SUBSTR(LC_WORK, 2).
   ASSIGN SEL-LIST:LIST-ITEMS = LC_Work.
   DISPLAY SEL-LIST
      WITH FRAME HELP-FRAME.
   APPLY "ENTRY" TO SEL-LIST.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

