&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE ALL-TEMP NO-UNDO LIKE ims.PRDREP.
DEFINE NEW GLOBAL SHARED TEMP-TABLE EXCL-TEMP NO-UNDO LIKE ims.PRDREP.
DEFINE NEW GLOBAL SHARED TEMP-TABLE JOIN-TEMP NO-UNDO LIKE ims.PRDREP.
DEFINE TEMP-TABLE SELECTED-TEMP NO-UNDO LIKE ims.PRDREP.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*----------------------------------------------------------------------------------------
         File: insur\reports\PivotTbl.w
  Description: Joins For Production Reports
  
  Author : Wassim EL-DEEK.
  
  notes: this version of PivotTbl creates the buttons dynamically 
         at run time.
         This program requires an include file in the main block : "{incl\CreateButt.i}"
      
------------------------------------------------------------------------------------------*/

{incl\sysvar.i}
{incl\Dialog.i}
{incl\GetProg.i}


/* ***************************  Definitions  ************************** */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT-OUTPUT PARAMETER pButtons            AS      CHAR NO-UNDO.
DEF INPUT-OUTPUT PARAMETER pData               AS      CHAR NO-UNDO.
DEF OUTPUT PARAMETER FName                     AS      CHAR NO-UNDO.
&ELSE
{incl\UIBisRUN.i}
DEF VAR  pButtons   AS      CHAR NO-UNDO.
DEF VAR  pData      AS      CHAR NO-UNDO. 
DEF VAR  FName      AS      CHAR NO-UNDO.   
ASSIGN   pButtons = "Period;XXX;C;YYY1;2,Product;XXX;;Asc.;1,Agent;XXX;;Asc.;1,Production;XXX;;Asc.;1,Person;XXX;;Asc.;1,JWSWU;XXX;;Asc.;1,EWREWR;XXX;;Asc.;1,"
         pData = "Net Premium;YYY1;Y;TOTAL,Number;YYY2;Y;,AMOUNT;YYY3;;,"
         FName = "PivTbl.txt". 
        
&ENDIF 




/* Local Variable Definitions ---                                       */




DEF VAR Btn1 AS  WIDGET-HANDLE   NO-UNDO.



DEF VAR RectCRow1   AS      DEC     NO-UNDO.
DEF VAR RectCRow2   AS      DEC     NO-UNDO.
DEF VAR RectCCol1   AS      DEC     NO-UNDO.
DEF VAR RectCCol2   AS      DEC     NO-UNDO.

DEF VAR RectRRow1   AS      DEC     NO-UNDO.
DEF VAR RectRRow2   AS      DEC     NO-UNDO.
DEF VAR RectRCol1   AS      DEC     NO-UNDO.
DEF VAR RectRCol2   AS      DEC     NO-UNDO.

DEF VAR RectDRow1   AS      DEC     NO-UNDO.
DEF VAR RectDRow2   AS      DEC     NO-UNDO.
DEF VAR RectDCol1   AS      DEC     NO-UNDO.
DEF VAR RectDCol2   AS      DEC     NO-UNDO.


DEF VAR COLCount    AS      INT     NO-UNDO.
DEF VAR ROWCount    AS      INT     NO-UNDO.
DEF VAR DATACount   AS      INT     NO-UNDO.

DEF VAR StartPos    AS      CHAR    NO-UNDO.
DEF VAR EndPos      AS      CHAR    NO-UNDO.
DEF VAR RectFlag    AS      CHAR    NO-UNDO.
DEF VAR InpString   AS  CHAR    NO-UNDO.


{incl\ExcelDef.i}
DEF VAR LC_Work     AS      CHAR    NO-UNDO.
DEF VAR vPercent    AS      INT     NO-UNDO.
DEF VAR vPercent2   AS      INT     NO-UNDO.
DEF VAR vClose      AS      LOG     NO-UNDO.
DEF VAR Num_Butt    AS      INT     NO-UNDO.
DEF VAR Num_ButtD   AS      INT     NO-UNDO.
DEF VAR Num_ButtD2  AS      INT     NO-UNDO.

DEF TEMP-TABLE CRBUTTONS
    FIELD Butt-Numb   AS  INTEGER 
    FIELD BUTT-HANDLE AS  WIDGET-HANDLE 
    FIELD Butt-Name   AS  CHAR
    FIELD Butt-Label  AS  CHAR
    FIELD Butt-Type   AS  CHAR
    FIELD Butt-ROW    AS  DEC
    FIELD Butt-COL    AS  DEC
    INDEX Butt-Name   IS UNIQUE PRIMARY Butt-Name ASCENDING.
    
DEF TEMP-TABLE DBUTTONS
    FIELD Butt-Numb   AS  INTEGER
    FIELD BUTT-HANDLE AS  WIDGET-HANDLE  
    FIELD Butt-Name   AS  CHAR
    FIELD Butt-Label  AS  CHAR
    FIELD Butt-Type   AS  CHAR
    FIELD Butt-ROW    AS  DEC
    FIELD Butt-COL    AS  DEC
    INDEX Butt-Name   IS UNIQUE PRIMARY Butt-Name ASCENDING. 

DEF TEMP-TABLE COLBUTTONS
    FIELD Butt-Numb   AS  INTEGER
    FIELD BUTT-HANDLE AS  WIDGET-HANDLE  
    FIELD Butt-Name   AS  CHAR
    FIELD Butt-Label  AS  CHAR
    FIELD Butt-Type   AS  CHAR
    FIELD Butt-ROW    AS  DEC
    FIELD Butt-COL    AS  DEC
    INDEX Butt-Name   IS UNIQUE PRIMARY Butt-Name ASCENDING.

DEF TEMP-TABLE ROWBUTTONS
    FIELD Butt-Numb   AS  INTEGER 
    FIELD BUTT-HANDLE AS  WIDGET-HANDLE 
    FIELD Butt-Name   AS  CHAR
    FIELD Butt-Label  AS  CHAR
    FIELD Butt-Type   AS  CHAR
    FIELD Butt-ROW    AS  DEC
    FIELD Butt-COL    AS  DEC
    INDEX Butt-Name   IS UNIQUE PRIMARY Butt-Name ASCENDING.
    
DEF TEMP-TABLE DATABUTTONS
    FIELD Butt-Numb   AS  INTEGER
    FIELD BUTT-HANDLE AS  WIDGET-HANDLE  
    FIELD Butt-Name   AS  CHAR
    FIELD Butt-Label  AS  CHAR
    FIELD Butt-Type   AS  CHAR
    FIELD Butt-ROW    AS  DEC
    FIELD Butt-COL    AS  DEC
    INDEX Butt-Name   IS UNIQUE PRIMARY Butt-Name ASCENDING.     

DEF TEMP-TABLE SORTORDER
    FIELD Butt-Name   AS  CHAR
    FIELD Sort-Option AS  CHAR
    FIELD Compute-Sub AS  CHAR  
    INDEX Butt-Name   IS UNIQUE PRIMARY Butt-Name ASCENDING.
    
DEF TEMP-TABLE PERCENTOF
    FIELD Perc-Label  AS  CHAR
    FIELD Perc-Option AS  CHAR
    INDEX Perc-Label  IS UNIQUE PRIMARY Perc-Label ASCENDING.
    
DEF STREAM R-STREAM.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS IMAGE-1 RECT-82 Btn_Close Btn_Cancel RECT-83 ~
RECT-Col RECT-81 RECT-Row RECT-Data RECT-84 RECT-SUB-3 RECT-SUB-2 cmb-Sort ~
Btn-SORTAdd cmb-Percent Btn-Add SEL-SORT SEL-PERCENT TGL-SubTot FL-Desc ~
TXT-COL TXT-ROW TXT-DATA FL-Percent FL-SortBy 
&Scoped-Define DISPLAYED-OBJECTS cmb-Sort cmb-Percent SEL-SORT SEL-PERCENT ~
TGL-SubTot FL-Desc TXT-COL TXT-ROW TXT-DATA FL-Percent FL-SortBy 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn-Add 
     IMAGE-UP FILE "adeicon\y-combo":U
     LABEL "Btn 1" 
     SIZE 5 BY 1.1.

DEFINE BUTTON Btn-SORTAdd 
     IMAGE-UP FILE "adeicon\y-combo":U
     LABEL "Btn 1" 
     SIZE 5 BY 1.1.

DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     IMAGE-UP FILE "icons\cancl1_u":U
     IMAGE-DOWN FILE "icons\cancl1_d":U
     IMAGE-INSENSITIVE FILE "icons\cancl1_h":U
     LABEL "" 
     SIZE 5.6 BY 1.24 TOOLTIP "Cancel"
     BGCOLOR 8 .

DEFINE BUTTON Btn_Close 
     IMAGE-UP FILE "icons\ok1_u":U
     IMAGE-DOWN FILE "icons\ok1_d":U
     IMAGE-INSENSITIVE FILE "icons\ok1_h":U
     LABEL "&Close" 
     SIZE 5.6 BY 1.24 TOOLTIP "O.K."
     FONT 1.

DEFINE VARIABLE cmb-Percent AS CHARACTER FORMAT "X(256)":U INITIAL "% OF Total" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "% OF Total","% OF ROW","% OF COL" 
     SIZE 33 BY 1.

DEFINE VARIABLE cmb-Sort AS CHARACTER FORMAT "X(256)":U INITIAL "Asc." 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Asc.","Desc." 
     SIZE 33 BY 1 NO-UNDO.

DEFINE VARIABLE FL-Desc AS CHARACTER FORMAT "X(256)":U INITIAL "Drag the Buttons to the desired position." 
      VIEW-AS TEXT 
     SIZE 39 BY .62
     FONT 1 NO-UNDO.

DEFINE VARIABLE FL-Percent AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 33 BY .62 NO-UNDO.

DEFINE VARIABLE FL-SortBy AS CHARACTER FORMAT "X(256)":U INITIAL "Sort By :" 
      VIEW-AS TEXT 
     SIZE 35 BY .62 NO-UNDO.

DEFINE VARIABLE TXT-COL AS CHARACTER FORMAT "X(256)":U INITIAL "C O L U M N S" 
      VIEW-AS TEXT 
     SIZE 15 BY .62
     BGCOLOR 15  NO-UNDO.

DEFINE VARIABLE TXT-DATA AS CHARACTER FORMAT "X(256)":U INITIAL "D A T A" 
      VIEW-AS TEXT 
     SIZE 9 BY .62
     BGCOLOR 7  NO-UNDO.

DEFINE VARIABLE TXT-ROW AS CHARACTER FORMAT "X(256)":U INITIAL "R O W S" 
      VIEW-AS TEXT 
     SIZE 9 BY .62
     BGCOLOR 15  NO-UNDO.

DEFINE IMAGE IMAGE-1
     FILENAME "P:/IMS28/GUI\pivot":U
     SIZE 41.2 BY 3.1.

DEFINE RECTANGLE RECT-81
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 20 BY 5.24.

DEFINE RECTANGLE RECT-82
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 44 BY 1.67.

DEFINE RECTANGLE RECT-83
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 44 BY 1.19.

DEFINE RECTANGLE RECT-84
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 20 BY 6.19.

DEFINE RECTANGLE RECT-Col
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 70 BY 2.86
     BGCOLOR 15 .

DEFINE RECTANGLE RECT-Data
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 50 BY 10
     BGCOLOR 7 .

DEFINE RECTANGLE RECT-Row
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 20 BY 10
     BGCOLOR 15 .

DEFINE RECTANGLE RECT-SUB-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 45 BY 6.19.

DEFINE RECTANGLE RECT-SUB-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 44 BY 6.19.

DEFINE VARIABLE SEL-PERCENT AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE SCROLLBAR-VERTICAL 
     SIZE 39 BY 3.1
     FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE SEL-SORT AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE SCROLLBAR-VERTICAL 
     SIZE 39 BY 2.38
     FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE TGL-SubTot AS LOGICAL INITIAL no 
     LABEL "Compute Subtotals" 
     VIEW-AS TOGGLE-BOX
     SIZE 26 BY .71 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     Btn_Close AT ROW 1.48 COL 86
     Btn_Cancel AT ROW 1.48 COL 92
     cmb-Sort AT ROW 21.24 COL 5 COLON-ALIGNED NO-LABEL
     Btn-SORTAdd AT ROW 21.24 COL 41
     cmb-Percent AT ROW 21.24 COL 54 COLON-ALIGNED NO-LABEL
     Btn-Add AT ROW 21.24 COL 90
     SEL-SORT AT ROW 22.67 COL 7 NO-LABEL
     SEL-PERCENT AT ROW 22.67 COL 56 NO-LABEL
     TGL-SubTot AT ROW 25.29 COL 7
     FL-Desc AT ROW 3.38 COL 53 COLON-ALIGNED NO-LABEL
     TXT-COL AT ROW 5.52 COL 30 COLON-ALIGNED NO-LABEL
     TXT-ROW AT ROW 8.38 COL 7 COLON-ALIGNED NO-LABEL
     TXT-DATA AT ROW 8.38 COL 41 COLON-ALIGNED NO-LABEL
     FL-Percent AT ROW 19.81 COL 54 COLON-ALIGNED NO-LABEL
     FL-SortBy AT ROW 20.52 COL 5 COLON-ALIGNED NO-LABEL
     IMAGE-1 AT ROW 1.24 COL 5
     RECT-82 AT ROW 1.24 COL 54
     RECT-83 AT ROW 3.14 COL 54
     RECT-Col AT ROW 5.29 COL 5
     RECT-81 AT ROW 5.29 COL 78
     RECT-Row AT ROW 8.14 COL 5
     RECT-Data AT ROW 8.14 COL 25
     RECT-84 AT ROW 11.95 COL 78
     "Data Percentage Options :" VIEW-AS TEXT
          SIZE 32 BY .95 AT ROW 19.57 COL 56
     "Cols / Rows Sort Options :" VIEW-AS TEXT
          SIZE 32 BY .71 AT ROW 19.81 COL 7
     RECT-SUB-3 AT ROW 20.05 COL 4
     RECT-SUB-2 AT ROW 20.05 COL 53
     SPACE(3.39) SKIP(0.23)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "PIVOT".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: ALL-TEMP T "?" NO-UNDO ims PRDREP
      TABLE: EXCL-TEMP T "NEW GLOBAL SHARED" NO-UNDO ims PRDREP
      TABLE: JOIN-TEMP T "NEW GLOBAL SHARED" NO-UNDO ims PRDREP
      TABLE: SELECTED-TEMP T "?" NO-UNDO ims PRDREP
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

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
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* PIVOT */
DO:
   APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn-Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn-Add MAIN-FRAME
ON CHOOSE OF Btn-Add IN FRAME MAIN-FRAME /* Btn 1 */
DO:
 DEF VAR SecString     AS  CHAR    NO-UNDO.  
  DEF VAR ThirdString     AS  CHAR    NO-UNDO.
    
IF FL-Percent:SCREEN-VALUE = "" THEN
    MESSAGE "You should select a Data Button first!" VIEW-AS ALERT-BOX ERROR.
ELSE DO:  
  ASSIGN InpString = FL-Percent:SCREEN-VALUE + "-" + cmb-Percent:SCREEN-VALUE.
  IF cmb-Percent:SCREEN-VALUE = "% OF Total" THEN
        ASSIGN SecString = FL-Percent:SCREEN-VALUE + "-" + "% OF ROW"
               ThirdString = FL-Percent:SCREEN-VALUE + "-" + "% OF COL".
  ELSE  IF cmb-Percent:SCREEN-VALUE = "% OF ROW" THEN
              ASSIGN SecString = FL-Percent:SCREEN-VALUE + "-" + "% OF Total"
                     ThirdString = FL-Percent:SCREEN-VALUE + "-" + "% OF COL".
        ELSE  ASSIGN SecString = FL-Percent:SCREEN-VALUE + "-" + "% OF Total"
                     ThirdString = FL-Percent:SCREEN-VALUE + "-" + "% OF ROW".
  
  IF FL-Percent:SCREEN-VALUE <> "" THEN DO:
      IF SEL-PERCENT:LOOKUP(InpString) = 0 AND SEL-PERCENT:LOOKUP(SecString) = 0 
          AND SEL-PERCENT:LOOKUP(ThirdString) = 0 THEN DO:
              
              FIND FIRST DATABUTTONS WHERE DATABUTTONS.Butt-Label = FL-Percent:SCREEN-VALUE NO-LOCK NO-ERROR.   
              IF AVAILABLE DATABUTTONS THEN DO:
                  SEL-PERCENT:ADD-FIRST(InpString).
                  CREATE PERCENTOF.
                       ASSIGN Perc-Label = FL-Percent:SCREEN-VALUE
                              Perc-Option = cmb-Percent:SCREEN-VALUE.
              END.
    
      RUN Create_PercButts.        
      END.
      ELSE DO:
        MESSAGE "Item '" + FL-Percent:SCREEN-VALUE + "' Already exists" VIEW-AS ALERT-BOX ERROR.
      END.
  END.
  
END.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn-SORTAdd
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn-SORTAdd MAIN-FRAME
ON CHOOSE OF Btn-SORTAdd IN FRAME MAIN-FRAME /* Btn 1 */
DO:
DEF VAR Sortstring  AS  CHAR    NO-UNDO.
DEF VAR TEMPLABEL   AS  CHAR    NO-UNDO.
DEF VAR TEMPPOS     AS  CHAR    NO-UNDO.
DEF VAR THESORTOP   AS  CHAR    NO-UNDO.  
DEF VAR K   AS INT  NO-UNDO.

FIND FIRST COLBUTTONS WHERE COLBUTTONS.Butt-Label = ENTRY(2,FL-SORTBY:SCREEN-VALUE," ") NO-LOCK NO-ERROR.
FIND FIRST ROWBUTTONS WHERE ROWBUTTONS.Butt-Label = ENTRY(2,FL-SORTBY:SCREEN-VALUE," ") NO-LOCK NO-ERROR.
IF NOT AVAILABLE COLBUTTONS AND NOT AVAILABLE ROWBUTTONS THEN DO:
    MESSAGE "Button '" ENTRY(2,FL-SORTBY:SCREEN-VALUE," ") "' is not a ROW field nor a COL field" VIEW-AS ALERT-BOX ERROR.
END.
ELSE DO:
    ASSIGN SortString = FL-SORTBY:SCREEN-VALUE + " " + cmb-Sort:SCREEN-VALUE
           TEMPLABEL = ENTRY(2,FL-SORTBY:SCREEN-VALUE," "). 

    DO K = 1 TO SEL-SORT:NUM-ITEMS:             /* Delete Corresponding value */
        IF ENTRY(3,SEL-SORT:ENTRY(K)," ") = TEMPLABEL THEN DO:
               ASSIGN TEMPPOS = ENTRY(2,SEL-SORT:ENTRY(K)," ").
               SEL-SORT:DELETE(K).
        END.
    END.
    FIND FIRST SORTORDER WHERE SORTORDER.Butt-Name = TEMPLABEL NO-LOCK NO-ERROR.
    IF AVAILABLE SORTORDER THEN
          DELETE SORTORDER.
    
    IF NUM-ENTRIES(SortString," ") = 5 THEN DO:
        SEL-SORT:ADD-FIRST(ENTRY(1,SortString," ") + " " + TEMPPOS + " " + ENTRY(2,SortString," ") + " " 
                      + ENTRY(3,SortString," ") + " " + ENTRY(4,SortString," ") + " " + ENTRY(5,SortString," ")).
    END.
    ELSE DO: 
        SEL-SORT:ADD-FIRST(ENTRY(1,SortString," ") + " " + TEMPPOS + " " + ENTRY(2,SortString," ") + " " 
                      + ENTRY(3,SortString," ") + " " + ENTRY(4,SortString," ") + " " + ENTRY(5,SortString," ") + " " + ENTRY(6,SortString," ")).
    END.
         
         IF cmb-Sort:SCREEN-VALUE <> "Asc." AND cmb-Sort:SCREEN-VALUE <> "Desc." THEN DO:
            FIND FIRST DATABUTTONS WHERE DATABUTTONS.Butt-Label = cmb-Sort:SCREEN-VALUE NO-LOCK NO-ERROR.
            IF AVAILABLE DATABUTTONS THEN
                ASSIGN THESORTOP = DATABUTTONS.Butt-Type.
         END.
         ELSE ASSIGN THESORTOP = cmb-Sort:SCREEN-VALUE.
                               
         CREATE SORTORDER.
            ASSIGN SORTORDER.Butt-Name = ENTRY(2,FL-SORTBY:SCREEN-VALUE," ")
                   SORTORDER.Sort-Option = THESORTOP.
                   
           IF TGL-SubTot:SCREEN-VALUE = "YES" THEN
                ASSIGN SORTORDER.Compute-Sub = "2".
           ELSE 
                ASSIGN SORTORDER.Compute-Sub = "1".



 END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel MAIN-FRAME
ON CHOOSE OF Btn_Cancel IN FRAME MAIN-FRAME
DO:
  ASSIGN FName = "".

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Close
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Close MAIN-FRAME
ON CHOOSE OF Btn_Close IN FRAME MAIN-FRAME /* Close */
DO:

RUN Generate( OUTPUT vClose).

IF Not vClose then 
            RETURN NO-APPLY.


END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cmb-Percent
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cmb-Percent MAIN-FRAME
ON VALUE-CHANGED OF cmb-Percent IN FRAME MAIN-FRAME
DO:
  ASSIGN InpString = FL-Percent:SCREEN-VALUE + "-" + cmb-Percent:SCREEN-VALUE.
 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-PERCENT
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-PERCENT MAIN-FRAME
ON DELETE-CHARACTER OF SEL-PERCENT IN FRAME MAIN-FRAME
DO:
   DEF VAR TEMPVAL       AS  CHAR    NO-UNDO.
 DEF VAR TEMPLABEL     AS  CHAR    NO-UNDO.
 
 ASSIGN TEMPVAL = SEL-PERCENT:SCREEN-VALUE
        TEMPLABEL = ENTRY(1,SEL-PERCENT:SCREEN-VALUE,"-").
 
 SEL-PERCENT:DELETE(TEMPVAL).
 FIND FIRST PERCENTOF WHERE PERCENTOF.Perc-Label = TEMPLABEL NO-LOCK NO-ERROR.
 IF AVAILABLE PERCENTOF THEN
    DELETE PERCENTOF.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-PERCENT MAIN-FRAME
ON MOUSE-SELECT-DBLCLICK OF SEL-PERCENT IN FRAME MAIN-FRAME
DO:
 
DEF VAR TEMPVAL       AS  CHAR    NO-UNDO.
 DEF VAR TEMPLABEL     AS  CHAR    NO-UNDO.
 DEF VAR Butt_Name     AS  HANDLE  NO-UNDO.
 DEF VAR temppos       AS  INT     NO-UNDO.
 
 ASSIGN TEMPVAL = SEL-PERCENT:SCREEN-VALUE
        TEMPLABEL = ENTRY(1,SEL-PERCENT:SCREEN-VALUE,"-").
 
 SEL-PERCENT:DELETE(TEMPVAL).
 FIND FIRST PERCENTOF WHERE PERCENTOF.Perc-Label = TEMPLABEL NO-LOCK NO-ERROR.
 IF AVAILABLE PERCENTOF THEN
    DELETE PERCENTOF.

 ASSIGN TEMPLABEL = "% " + TEMPLABEL.
 FIND FIRST DATABUTTONS WHERE DATABUTTONS.Butt-Label = TEMPLABEL NO-LOCK NO-ERROR.
 IF AVAILABLE DATABUTTONS THEN DO:
    ASSIGN Butt_Name = DATABUTTONS.Butt-Handle
           temppos = DATABUTTONS.Butt-Numb.
    DELETE DATABUTTONS.
    FIND FIRST DBUTTONS WHERE DBUTTONS.Butt-Handle = Butt_Name NO-LOCK NO-ERROR.
    IF AVAILABLE DBUTTONS THEN
        DELETE DBUTTONS.
    
    DELETE WIDGET Butt_Name.
    ASSIGN DataCount = DataCount - 1.
           /*Num_ButtD2 = Num_ButtD2 - 1.*/
           
    FOR EACH DATABUTTONS WHERE DATABUTTONS.Butt-Numb > temppos NO-LOCK:
       ASSIGN DATABUTTONS.Butt-Numb = DATABUTTONS.Butt-Numb - 1.
    END.
    FOR EACH DBUTTONS NO-LOCK:
       ASSIGN DBUTTONS.Butt-Numb = DBUTTONS.Butt-Numb - 1.
    END.

    RUN Reposition_Data.
 END.
 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-SORT
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-SORT MAIN-FRAME
ON MOUSE-SELECT-DBLCLICK OF SEL-SORT IN FRAME MAIN-FRAME
DO:
 /*DEF VAR TEMPVAL       AS  CHAR    NO-UNDO.
 DEF VAR TEMPLABEL     AS  CHAR    NO-UNDO.
 
 ASSIGN TEMPVAL = SEL-PERCENT:SCREEN-VALUE
        TEMPLABEL = ENTRY(1,SEL-PERCENT:SCREEN-VALUE,"-").
 
 SEL-PERCENT:DELETE(TEMPVAL).
 FIND FIRST PERCENTOF WHERE PERCENTOF.Perc-Label = TEMPLABEL NO-LOCK NO-ERROR.
 IF AVAILABLE PERCENTOF THEN
    DELETE PERCENTOF.*/

 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME TGL-SubTot
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TGL-SubTot MAIN-FRAME
ON VALUE-CHANGED OF TGL-SubTot IN FRAME MAIN-FRAME /* Compute Subtotals */
DO:

DEF VAR SCriteria   AS  CHAR    NO-UNDO.

ASSIGN SCriteria = ENTRY(2,FL-SORTBY:SCREEN-VALUE," ").

FIND FIRST SORTORDER WHERE SORTORDER.Butt-Name = SCriteria NO-LOCK NO-ERROR.
   IF AVAILABLE SORTORDER THEN
        IF SORTORDER.Compute-Sub= "1" OR SORTORDER.Compute-Sub= "" THEN
                ASSIGN SORTORDER.Compute-Sub = "2".
        ELSE 
                ASSIGN SORTORDER.Compute-Sub = "1".
 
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
   

/******************************************************************************/
/* Do not remove this line; this include file creates the buttons dynamically.*/


{incl\CreateButt.i}


/******************************************************************************/
  
  
   DO I = 1 TO Num_Butt:
      IF ENTRY(3,ENTRY(I,pButtons),";") = "C" THEN DO:
        FIND FIRST CRBUTTONS WHERE CRBUTTONS.Butt-Label = ENTRY(1,ENTRY(I,pButtons),";") NO-LOCK NO-ERROR.
        IF AVAILABLE CRBUTTONS THEN 
            RUN OutTo_COLS(CRBUTTONS.Butt-HANDLE,CRBUTTONS.Butt-Numb,CRBUTTONS.Butt-ROW,CRBUTTONS.Butt-COL).
       END.
      ELSE DO: 
        IF ENTRY(3,ENTRY(I,pButtons),";") = "R" THEN DO:
            FIND FIRST CRBUTTONS WHERE CRBUTTONS.Butt-Label = ENTRY(1,ENTRY(I,pButtons),";") NO-LOCK NO-ERROR.
            IF AVAILABLE CRBUTTONS THEN DO:
                RUN OutTo_ROWS(CRBUTTONS.Butt-HANDLE,CRBUTTONS.Butt-Numb,CRBUTTONS.Butt-ROW,CRBUTTONS.Butt-COL).
                ASSIGN CRBUTTONS.Butt-HANDLE:COL = CRBUTTONS.Butt-HANDLE:COL + 4.9.
            END.
        END.
      END.
   END.

   DO I = 1 TO Num_ButtD: 
      IF ENTRY(3,ENTRY(I,pData),";") = "Y" THEN DO:
        FIND FIRST DBUTTONS WHERE DBUTTONS.Butt-TYPE = ENTRY(2,ENTRY(I,pData),";") NO-LOCK NO-ERROR.
        IF AVAILABLE DBUTTONS THEN      
            RUN Move_DTtoCols(DBUTTONS.Butt-HANDLE,DBUTTONS.Butt-Numb,DBUTTONS.Butt-ROW,DBUTTONS.Butt-COL).
      END.  
   END.
   
   RUN Process_SortOrder.
   RUN Process_SubTotal.
   RUN Process_Percent.
   run Process_SavedPerc. 
   RUN enable_UI.
   
     
   ASSIGN RectCRow1 = RECT-COL:ROW
          RectCRow2 = RECT-COL:ROW + 2.6
          RectCCol1 = RECT-COL:Col  
          RectCCol2 = RECT-COL:Col + 70
          RectRRow1 = RECT-ROW:ROW
          RectRRow2 = RECT-ROW:ROW + 7.86
          RectRCol1 = RECT-ROW:Col  
          RectRCol2 = RECT-ROW:Col + 10
          RectDRow1 = RECT-DATA:ROW
          RectDRow2 = RECT-DATA:ROW + 7
          RectDCol1 = RECT-DATA:Col
          RectDCol2 = RECT-DATA:Col + 40.


  
   
   
  

   {incl\ExclProc.i}
   WAIT-FOR CHOOSE OF Btn_Close.
   
           
          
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE COLS_ToOUT MAIN-FRAME 
PROCEDURE COLS_ToOUT :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------------------------*/
DEF INPUT PARAMETER     Btn_Name    AS  HANDLE  NO-UNDO.
DEF INPUT PARAMETER     Butt-Pos    AS INTEGER  NO-UNDO.
DEF INPUT PARAMETER     IniRow      AS DEC      NO-UNDO.   
DEF INPUT PARAMETER     IniCol      AS DEC      NO-UNDO.

def var tempname as handle no-undo.
def var temppos as integer no-undo.
def var temprow as dec no-undo.
def var tempcol as dec no-undo.

DO WITH FRAME MAIN-FRAME:
    ASSIGN tempname = btn_Name
           temppos = butt-pos
           temprow = Btn_Name:ROW   
           tempcol = Btn_Name:Col
                
           Btn_Name:Row = IniRow
           Btn_Name:Col = IniCoL
           Btn_Name:SELECTABLE = FALSE
           ColCount = ColCount - 1.
                        
    IF ColCount = 4 OR ColCount = 8 Then
           ASSIGN  RECT-ROW:ROW = RECT-ROW:ROW - 1
                   RECT-DATA:ROW = RECT-DATA:ROW - 1 
                   TXT-ROW:ROW = TXT-ROW:ROW - 1
                   TXT-DATA:ROW = TXT-DATA:ROW - 1
                   RECT-COL:HEIGHT = RECT-COL:HEIGHT - 1.
           IF ColCount = 4 THEN
                    ASSIGN RectFlag = "OneROW".
           ELSE IF ColCount = 8 THEN
                    ASSIGN RectFlag = "TwoROWS". 

          /*********** DELETE SORTORDER       ******************/
           FIND FIRST SORTORDER WHERE SORTORDER.Butt-Name = Btn_Name:LABEL NO-LOCK NO-ERROR.
           IF AVAILABLE SORTORDER THEN
                         DELETE SORTORDER.   
                    
           DO I = 1 TO SEL-SORT:NUM-ITEMS:
                  IF ENTRY(3,SEL-SORT:ENTRY(I)," ") = Btn_Name:LABEL THEN DO:
                            SEL-SORT:DELETE(I).
                  END.
           END.
                        
           FIND FIRST COLBUTTONS WHERE COLBUTTONS.Butt-Name = Btn_Name:Name NO-LOCK NO-ERROR.
                 
           IF AVAILABLE COLBUTTONS THEN do:
                 ASSIGN Temppos = COLBUTTONS.Butt-Numb.
                        DELETE COLBUTTONS.
           END.
           FOR EACH COLBUTTONS WHERE COLBUTTONS.Butt-Numb > Temppos NO-LOCK:
                 ASSIGN COLBUTTONS.Butt-Numb = COLBUTTONS.Butt-Numb - 1.
           END.
                 
           RUN REPOSITION_COLS.
           RUN REPOSITION_DATA.
                
END.                 

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE COLS_ToROWS MAIN-FRAME 
PROCEDURE COLS_ToROWS :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DEF INPUT PARAMETER   Btn_Name    AS HANDLE   NO-UNDO.
DEF INPUT PARAMETER   Butt-Pos    AS INTEGER  NO-UNDO.
DEF INPUT PARAMETER   IniRow      AS DEC      NO-UNDO.   
DEF INPUT PARAMETER   IniCol      AS DEC      NO-UNDO.   

def var tempname as handle no-undo.
def var temppos as integer no-undo.
def var temprow as dec no-undo.
def var tempcol as dec no-undo.
DEF VAR SortString  AS  CHAR    NO-UNDO.
DEF VAR TEMPLABEL   AS  CHAR    NO-UNDO.
DEF VAR K           AS  INT     NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    Assign  RowCount = RowCount + 1
            ColCount = ColCount - 1.
            
    IF ColCount = 4 OR ColCount = 8 Then
           ASSIGN  RECT-ROW:ROW = RECT-ROW:ROW - 1
                   RECT-DATA:ROW = RECT-DATA:ROW - 1 
                   TXT-ROW:ROW = TXT-ROW:ROW - 1
                   TXT-DATA:ROW = TXT-DATA:ROW - 1
                   RECT-COL:HEIGHT = RECT-COL:HEIGHT - 1.
           IF ColCount = 4 THEN
                    ASSIGN RectFlag = "OneROW".
           ELSE IF ColCount = 8 THEN
                    ASSIGN RectFlag = "TwoROWS". 
    
    IF RowCount = 6 THEN
               /*ASSIGN Rect-Row:HEIGHT = Rect-ROW:HEIGHT + 1
                      Rect-DATA:HEIGHT = Rect-DATA:HEIGHT + 1.*/
            .                         
          ELSE IF RowCount >= 8 THEN DO:
                     MESSAGE "Cannot Accept more than '7' rows".
                     ASSIGN Btn_Name:Row = IniRow
                            Btn_Name:Col = IniCoL
                            RowCount = RowCount - 1
                            ColCount = ColCount + 1.
                            
                     RUN REPOSITION_COLS.
                /*     FIND FIRST COLBUTTONS WHERE COLBUTTONS.Butt-Name = Btn_Name:Name NO-LOCK NO-ERROR.
                     IF AVAILABLE COLBUTTONS THEN
                        DELETE COLBUTTONS.*/
                     RETURN NO-APPLY.
         END.  
                       
    FIND FIRST COLBUTTONS WHERE COLBUTTONS.Butt-Name = Btn_Name:Name NO-LOCK NO-ERROR.
    IF AVAILABLE COLBUTTONS THEN DO:
          CREATE ROWBUTTONS.
              ASSIGN ROWBUTTONS.Butt-Numb = RowCount
                     ROWBUTTONS.Butt-Name = COLBUTTONS.Butt-Name
                     ROWBUTTONS.Butt-Handle = COLBUTTONS.Butt-Handle 
                     ROWBUTTONS.Butt-Label = COLBUTTONS.Butt-Label
                     ROWBUTTONS.Butt-Type = COLBUTTONS.Butt-Type
                     ROWBUTTONS.Butt-ROW = IF ColCount < 4 AND RowCount <> 4 THEN ((RowCount) * Btn_Name:Height) + RectRRow1
                                           ELSE IF ColCount <= 7 THEN ((RowCount) * Btn_Name:Height) + RectRRow1 + 1
                                           ELSE ((RowCount) * Btn_Name:Height) + RectRRow1 + 3.
                     ROWBUTTONS.Butt-COL = RectRCol1 + 1.6.                                                    
                             
                 
          ASSIGN Btn_Name:ROW = ROWBUTTONS.Butt-ROW
                 Btn_Name:COL = ROWBUTTONS.Butt-COL.
                 Temppos = COLBUTTONS.Butt-Numb.
                 
          DELETE COLBUTTONS.
          FOR EACH COLBUTTONS WHERE COLBUTTONS.Butt-Numb > Temppos NO-LOCK:
                ASSIGN COLBUTTONS.Butt-Numb = COLBUTTONS.Butt-Numb - 1.
          END. 
          
          /* process sort change ... */
            ASSIGN FL-SortBy:SCREEN-VALUE = "Sort Rows " + Btn_Name:LABEL + " By :".
            ASSIGN SortString = FL-SORTBY:SCREEN-VALUE + " " + cmb-Sort:SCREEN-VALUE
                      TEMPLABEL = ENTRY(3,FL-SORTBY:SCREEN-VALUE," "). 
               
               DO K = 1 TO SEL-SORT:NUM-ITEMS:             /* Delete Corresponding value */
                   IF ENTRY(3,SEL-SORT:ENTRY(K)," ") = TEMPLABEL THEN DO:
                          SEL-SORT:DELETE(K).
                   END.
               END.
                           
               SEL-SORT:ADD-FIRST(SortString).

          
             
          RUN REPOSITION_COLS.       
          RUN REPOSITION_ROWS.
         
    END. 
                         
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Create_PercButts MAIN-FRAME 
PROCEDURE Create_PercButts :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

ASSIGN Num_ButtD = Num_ButtD + 1
       Num_ButtD2 = Num_ButtD2 + 1.

DO WITH FRAME MAIN-FRAME:
   CREATE DBUTTONS.
       ASSIGN DBUTTONS.Butt-Numb = Num_ButtD + Num_ButtD2 + 1
              DBUTTONS.Butt-Name = "BUTTOND" + STRING(Num_ButtD + Num_ButtD2) 
              DBUTTONS.Butt-Label = "% " + FL-Percent:SCREEN-VALUE
              DBUTTONS.Butt-Type = "%"
              DBUTTONS.Butt-ROW = 8
              DBUTTONS.Butt-COL = 10.
            
                    
  CREATE BUTTON Btn1
       ASSIGN ROW = 8 
              COL = 10 
              LABEL = "% " + FL-Percent:SCREEN-VALUE
              FRAME = FRAME MAIN-FRAME:HANDLE
              SENSITIVE = TRUE
              VISIBLE = TRUE
              MOVABLE = FALSE
              SELECTABLE = FALSE
              FONT = 1
              WIDTH = 16
              HEIGHT = 1.19
              NAME = "BUTTOND" + STRING(Num_ButtD)
          TRIGGERS:
              ON SELECTION DO:
                 DO WITH FRAME MAIN-FRAME:
                    ASSIGN BTN1:MOVABLE = FALSE.
                    /*ASSIGN FL-Percent:SCREEN-VALUE = ENTRY(2,Btn1:Label," ") .
                    MESSAGE FL-Percent:SCREEN-VALUE.*/
                 END.
              END.
           END TRIGGERS. 
              
  ASSIGN DBUTTONS.Butt-HANDLE = Btn1
         k = k + 0.19           
         DATACOUNT = DATACOUNT + 1.
 
  CREATE DATABUTTONS.
        ASSIGN DATABUTTONS.Butt-Numb = DataCount
               DATABUTTONS.Butt-Name = DBUTTONS.Butt-Name
               DATABUTTONS.Butt-Handle = DBUTTONS.Butt-Handle
               DATABUTTONS.Butt-Label = DBUTTONS.Butt-Label
               DATABUTTONS.Butt-Type = DBUTTONS.Butt-Type
               DATABUTTONS.Butt-ROW = 8 
               DATABUTTONS.Butt-COL = 10. 
                   
        ASSIGN BTN1:ROW = DATABUTTONS.Butt-ROW
               BTN1:COL = DATABUTTONS.Butt-COL.
                     
  run reposition_data.

END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Del_PercButt MAIN-FRAME 
PROCEDURE Del_PercButt :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER Btn_Name AS HANDLE NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    FIND FIRST DATABUTTONS WHERE DATABUTTONS.Butt-Handle = Btn_Name NO-LOCK NO-ERROR.
    IF AVAILABLE DATABUTTONS THEN
        DELETE DATABUTTONS.
    FIND FIRST DBUTTONS WHERE DBUTTONS.Butt-Handle = Btn_Name NO-LOCK NO-ERROR.
    IF AVAILABLE DBUTTONS THEN
        DELETE DBUTTONS.
    
    DELETE WIDGET Btn_Name.
    
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-FRAME _DEFAULT-DISABLE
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-FRAME _DEFAULT-ENABLE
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
  DISPLAY cmb-Sort cmb-Percent SEL-SORT SEL-PERCENT TGL-SubTot FL-Desc TXT-COL 
          TXT-ROW TXT-DATA FL-Percent FL-SortBy 
      WITH FRAME MAIN-FRAME.
  ENABLE IMAGE-1 RECT-82 Btn_Close Btn_Cancel RECT-83 RECT-Col RECT-81 RECT-Row 
         RECT-Data RECT-84 RECT-SUB-3 RECT-SUB-2 cmb-Sort Btn-SORTAdd 
         cmb-Percent Btn-Add SEL-SORT SEL-PERCENT TGL-SubTot FL-Desc TXT-COL 
         TXT-ROW TXT-DATA FL-Percent FL-SortBy 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Generate MAIN-FRAME 
PROCEDURE Generate :
/*------------------------------------------------------------------------------
  Purpose:  Generate a .txt file with the selected informations.  
  Parameters:  <none>
  Notes:       
--------------------------------------------------------------------------------*/
DEF OUTPUT PARAMETER vClose AS LOG NO-UNDO.

DEF VAR I           AS   INT     NO-UNDO. 
DEF VAR LI_NBR      AS   INT     NO-UNDO.
DEF VAR LC_FileName AS   CHAR    NO-UNDO.
DEF VAR COLVAR      AS   CHAR    NO-UNDO.
DEF VAR ROWVAR      AS   CHAR    NO-UNDO.
DEF VAR DATAVAR     AS   CHAR    NO-UNDO.
DEF VAR TCOLVAR     AS   CHAR    NO-UNDO.
DEF VAR TROWVAR     AS   CHAR    NO-UNDO.
DEF VAR TDATAVAR    AS   CHAR    NO-UNDO.
DEF VAR PERCVAR     AS   CHAR    NO-UNDO.
DEF VAR SORTVAR     AS   CHAR    NO-UNDO.

DEF VAR COL-ARR     AS   CHAR    NO-UNDO EXTENT 12.
DEF VAR ROW-ARR     AS   CHAR    NO-UNDO EXTENT 12.
DEF VAR DATA-ARR    AS   CHAR    NO-UNDO EXTENT 12.
DEF VAR TCOL-ARR    AS   CHAR    NO-UNDO EXTENT 12.
DEF VAR TROW-ARR    AS   CHAR    NO-UNDO EXTENT 12.
DEF VAR TDATA-ARR   AS   CHAR    NO-UNDO EXTENT 12.
DEF VAR PERC-ARR    AS   CHAR    NO-UNDO EXTENT 25.
DEF VAR SORT-ARR    AS   CHAR    NO-UNDO EXTENT 35.


DO WITH FRAME MAIN-FRAME:
    FIND FIRST DATABUTTONS NO-LOCK NO-ERROR.
    IF NOT AVAILABLE DATABUTTONS THEN DO:
        MESSAGE "At Least one Data field must be entered in the Data Area" VIEW-AS ALERT-BOX ERROR.
        ASSIGN vClose = FALSE.
    END.
    ELSE DO:
        ASSIGN vClose = TRUE.
        ASSIGN FName = "PivTbl.txt"
               LC_FileName = GC_Dir + "PivTbl.txt".
    
    
        OUTPUT STREAM R-STREAM TO VALUE(LC_FileName).
        
                   
        FOR EACH COLBUTTONS NO-LOCK:
            ASSIGN COLVAR = COLVAR + COLBUTTONS.Butt-Label + ","
                   TCOLVAR = TCOLVAR + COLBUTTONS.Butt-Type + ",".
        END.
        FOR EACH ROWBUTTONS NO-LOCK:
            ASSIGN ROWVAR = ROWVAR + ROWBUTTONS.Butt-Label + ","
                   TROWVAR = TROWVAR + ROWBUTTONS.Butt-Type + ",". 
        END.
        FOR EACH DATABUTTONS NO-LOCK:
            IF SUBSTRING(DATABUTTONS.Butt-Label,1,1) <> "%"  THEN
                ASSIGN DATAVAR = DATAVAR + DATABUTTONS.Butt-Label + ","
                       TDATAVAR = TDATAVAR + DATABUTTONS.Butt-Type + ",". 
        END.
       /* MESSAGE DATAVAR TDATAVAR.*/
        FOR EACH PERCENTOF NO-LOCK:
            ASSIGN PERCVAR = PERCVAR + PERCENTOF.PERC-Label + "," + PERCENTOF.PERC-Option + ",".
        END.
        FOR EACH SORTORDER NO-LOCK:
            IF SORTORDER.Sort-Option = "Asc." OR SORTORDER.Sort-Option = "Desc." THEN
                ASSIGN SORTVAR = SORTVAR + SORTORDER.Butt-Name + "," + SORTORDER.Sort-Option + "," + SORTORDER.Compute-Sub + ",".
            ELSE DO:
                FIND FIRST DATABUTTONS WHERE DATABUTTONS.Butt-Type = SORTORDER.Sort-Option NO-LOCK NO-ERROR.
                IF AVAILABLE DATABUTTONS THEN DO:
                    ASSIGN SORTVAR = SORTVAR + SORTORDER.Butt-Name + "," + DATABUTTONS.Butt-Label + "," + SORTORDER.Compute-Sub + ",".
                END.
            END.
        END.
    
        DO I = 1 TO NUM-ENTRIES(COLVAR):
            ASSIGN COL-ARR[I] = ENTRY(I,COLVAR)
                   TCOL-ARR[I] = ENTRY(I,TCOLVAR). 
        END.
        DO I = 1 TO NUM-ENTRIES(ROWVAR):
            ASSIGN ROW-ARR[I] = ENTRY(I,ROWVAR)
                   TROW-ARR[I] = ENTRY(I,TROWVAR). 
        END.
        DO I = 1 TO NUM-ENTRIES(DATAVAR):
            ASSIGN DATA-ARR[I] = ENTRY(I,DATAVAR)
                   TDATA-ARR[I] = ENTRY(I,TDATAVAR). 
        END.
        DO I = 1 TO NUM-ENTRIES(PERCVAR):
            ASSIGN PERC-ARR[I] = ENTRY(I,PERCVAR).
        END.
        DO I = 1 TO NUM-ENTRIES(SORTVAR):
            ASSIGN SORT-ARR[I] = ENTRY(I,SORTVAR).
        END.
          
        EXPORT STREAM R-STREAM DELIMITER "," Col-Arr[1] Col-Arr[2] Col-Arr[3] Col-Arr[4]
                                             Col-Arr[5] Col-Arr[6] Col-Arr[7] Col-Arr[8]
                                             Col-Arr[9] Col-Arr[10] Col-Arr[11] Col-Arr[12].
        
        EXPORT STREAM R-STREAM DELIMITER "," TCol-Arr[1] TCol-Arr[2] TCol-Arr[3] TCol-Arr[4]
                                             TCol-Arr[5] TCol-Arr[6] TCol-Arr[7] TCol-Arr[8]
                                             TCol-Arr[9] TCol-Arr[10] TCol-Arr[11] TCol-Arr[12].
                           
        EXPORT STREAM R-STREAM DELIMITER "," ROW-Arr[1] ROW-Arr[2] ROW-Arr[3] ROW-Arr[4]
                                             ROW-Arr[5] ROW-Arr[6] ROW-Arr[7] ROW-Arr[8]
                                             ROW-Arr[9] ROW-Arr[10] ROW-Arr[11] ROW-Arr[12].
        
        EXPORT STREAM R-STREAM DELIMITER "," TROW-Arr[1] TROW-Arr[2] TROW-Arr[3] TROW-Arr[4]
                                             TROW-Arr[5] TROW-Arr[6] TROW-Arr[7] TROW-Arr[8]
                                             TROW-Arr[9] TROW-Arr[10] TROW-Arr[11] TROW-Arr[12].
         
        EXPORT STREAM R-STREAM DELIMITER "," DATA-Arr[1] DATA-Arr[2] DATA-Arr[3] DATA-Arr[4]
                                             DATA-Arr[5] DATA-Arr[6] DATA-Arr[7] DATA-Arr[8]
                                             DATA-Arr[9] DATA-Arr[10] DATA-Arr[11] DATA-Arr[12].
        
        EXPORT STREAM R-STREAM DELIMITER "," TDATA-Arr[1] TDATA-Arr[2] TDATA-Arr[3] TDATA-Arr[4]
                                             TDATA-Arr[5] TDATA-Arr[6] TDATA-Arr[7] TDATA-Arr[8]
                                             TDATA-Arr[9] TDATA-Arr[10] TDATA-Arr[11] TDATA-Arr[12].
        
        EXPORT STREAM R-STREAM DELIMITER "," SORT-Arr[1] SORT-Arr[2] SORT-Arr[3] SORT-Arr[4]
                                             SORT-Arr[5] SORT-Arr[6] SORT-Arr[7] SORT-Arr[8]
                                             SORT-Arr[9] SORT-Arr[10] SORT-Arr[11] SORT-Arr[12]
                                             SORT-Arr[13] SORT-Arr[14] SORT-Arr[15] SORT-Arr[16]
                                             SORT-Arr[17] SORT-Arr[18] SORT-Arr[19] SORT-Arr[20]
                                             SORT-Arr[21] SORT-Arr[22] SORT-Arr[23] SORT-Arr[24]
                                             SORT-Arr[25] SORT-Arr[26] SORT-Arr[27] SORT-Arr[28]
                                             SORT-Arr[29] SORT-Arr[30] SORT-Arr[31] SORT-Arr[32]
                                             SORT-Arr[33] SORT-Arr[34].
                                             
        EXPORT STREAM R-STREAM DELIMITER "," PERC-Arr[1] PERC-Arr[2] PERC-Arr[3] PERC-Arr[4]
                                             PERC-Arr[5] PERC-Arr[6] PERC-Arr[7] PERC-Arr[8]
                                             PERC-Arr[9] PERC-Arr[10] PERC-Arr[11] PERC-Arr[12]
                                             PERC-Arr[13] PERC-Arr[14] PERC-Arr[15] PERC-Arr[16]
                                             PERC-Arr[17] PERC-Arr[18] PERC-Arr[19] PERC-Arr[20]
                                             PERC-Arr[21].
                                             
                                             
        OUTPUT STREAM R-STREAM CLOSE.
        
        
        /******************** prepare and return output parameters... ********************/
        
        ASSIGN pButtons = ""
               pData = "".
               
        FOR EACH CRBUTTONS NO-LOCK:
            FIND FIRST COLBUTTONS WHERE COLBUTTONS.Butt-Label = CRBUTTONS.Butt-Label NO-LOCK NO-ERROR.
            IF AVAILABLE COLBUTTONS THEN DO:
                FIND FIRST SORTORDER WHERE SORTORDER.Butt-Name = CRBUTTONS.Butt-Label NO-LOCK NO-ERROR.
                IF AVAILABLE SORTORDER THEN DO:
                    ASSIGN pButtons = pButtons + COLBUTTONS.Butt-Label + ";" + COLBUTTONS.Butt-Type + ";"
                                               + "C" + ";" + SORTORDER.Sort-Option + ";" + SORTORDER.Compute-Sub + ",". 
                END.
            END.
            ELSE DO:
                FIND FIRST ROWBUTTONS WHERE ROWBUTTONS.Butt-Label = CRBUTTONS.Butt-Label NO-LOCK NO-ERROR.
                IF AVAILABLE ROWBUTTONS THEN DO:
                    FIND FIRST SORTORDER WHERE SORTORDER.Butt-Name = CRBUTTONS.Butt-Label NO-LOCK NO-ERROR.
                    IF AVAILABLE SORTORDER THEN DO:
                        ASSIGN pButtons = pButtons + ROWBUTTONS.Butt-Label + ";" + ROWBUTTONS.Butt-Type + ";"
                                                   + "R" + ";" + SORTORDER.Sort-Option + ";" + SORTORDER.Compute-Sub + ",". 
                    END.
                END.
                ELSE DO:
                    ASSIGN pButtons = pButtons + CRBUTTONS.Butt-Label + ";" + CRBUTTONS.Butt-Type + ";" + "" 
                                               + ";" + "Asc." + ";" + "1" + ",". 
                END.
            END.
        END.
        
        FOR EACH DBUTTONS NO-LOCK:
            FIND FIRST DATABUTTONS WHERE DATABUTTONS.Butt-Label = DBUTTONS.Butt-Label NO-LOCK NO-ERROR.
            IF AVAILABLE DATABUTTONS THEN DO:
                FIND FIRST PERCENTOF WHERE PERCENTOF.Perc-Label = DATABUTTONS.Butt-Label NO-LOCK NO-ERROR.
                IF AVAILABLE PERCENTOF THEN DO:
                    ASSIGN pData = pData + DATABUTTONS.Butt-Label + ";" + DATABUTTONS.Butt-Type + ";"
                                  + "Y" + ";" + PERCENTOF.Perc-option + ",".
                END.
            END.
            ELSE 
                ASSIGN pData = pData + DBUTTONS.Butt-Label + ";" + DBUTTONS.Butt-Type + ";"
                                  + "" + ";" + "" + ",".

        END.
     
    END.
         

END.


END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Get_EndPos MAIN-FRAME 
PROCEDURE Get_EndPos :
/*------------------------------------------------------------------------------
  Purpose:  Returns the Ending Position (Drop position) of a button.   
  Parameters:  Input: Handle to the Button.
               Output: String identifying the position. 
  Notes:       
------------------------------------------------------------------------------*/

DEF INPUT   PARAMETER   Btn_Name    AS HANDLE   NO-UNDO.
DEF OUTPUT  PARAMETER  EndPos    AS CHAR     NO-UNDO.

IF Btn_Name:Row >= RectCRow1 AND Btn_Name:Row <= RectCRow2
       AND Btn_Name:Col >= RectCCol1 AND Btn_Name:Col <= RectCCol2 THEN 
       
            ASSIGN EndPos = "ColsRect".
  
ELSE IF Btn_Name:Row >= RectRRow1 AND Btn_Name:Row <= RectRRow2
          AND Btn_Name:Col >= RectRCol1 AND Btn_Name:Col <= RectRCol2 THEN 
          
            ASSIGN EndPos = "RowsRect".
       
     ELSE IF Btn_Name:Row >= RectDRow1 AND Btn_Name:Row <= RectDRow2
                AND Btn_Name:Col >= RectDCol1 AND Btn_Name:Col <= RectDCol2 THEN 
                
                 ASSIGN EndPos = "DataRect".
                 
          ELSE ASSIGN EndPos = "OutSide"  .
          


END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Get_StartPos MAIN-FRAME 
PROCEDURE Get_StartPos :
/*------------------------------------------------------------------------------
   Purpose:  Returns the Starting Position of a button.   
  Parameters:  Input: Handle to the Button.
               Output: String identifying the position. 
  Notes:       
------------------------------------------------------------------------------*/

DEF INPUT   PARAMETER   Btn_Name    AS HANDLE   NO-UNDO.
DEF OUTPUT  PARAMETER   StartPos    AS CHAR     NO-UNDO.

IF Btn_Name:Row >= RectCRow1 AND Btn_Name:Row <= RectCRow2
       AND Btn_Name:Col >= RectCCol1 AND Btn_Name:Col <= RectCCol2 THEN 
       
            ASSIGN StartPos = "ColsRect".
  
ELSE IF Btn_Name:Row >= RectRRow1 AND Btn_Name:Row <= RectRRow2
          AND Btn_Name:Col >= RectRCol1 AND Btn_Name:Col <= RectRCol2 THEN 
          
            ASSIGN StartPos = "RowsRect".
       
     ELSE IF Btn_Name:Row >= RectDRow1 AND Btn_Name:Row <= RectDRow2
                AND Btn_Name:Col >= RectDCol1 AND Btn_Name:Col <= RectDCol2 THEN 
                
                 ASSIGN StartPos = "DataRect".
                 
          ELSE ASSIGN StartPos = "OutSide"  .
          


END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Move_DTtoCols MAIN-FRAME 
PROCEDURE Move_DTtoCols :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER   Btn_Name    AS HANDLE   NO-UNDO.
DEF INPUT PARAMETER   Butt-Pos    AS INTEGER  NO-UNDO.
DEF INPUT PARAMETER   IniRow      AS DEC      NO-UNDO.   
DEF INPUT PARAMETER   IniCol      AS DEC      NO-UNDO.

 
DO WITH FRAME MAIN-FRAME:

   ASSIGN DataCount = DataCount + 1.
   
    FIND FIRST DATABUTTONS WHERE DATABUTTONS.Butt-Name = Btn_Name:Name NO-LOCK NO-ERROR.
    IF AVAILABLE DATABUTTONS THEN DO:
        MESSAGE "Button Already exists !" VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
    END.
                
   FIND FIRST DBUTTONS WHERE DBUTTONS.Butt-Name = Btn_Name:Name NO-LOCK NO-ERROR.
   IF AVAILABLE DBUTTONS THEN DO:
        CREATE DATABUTTONS.
             ASSIGN DATABUTTONS.Butt-Numb = DataCount
                    DATABUTTONS.Butt-Name = DBUTTONS.Butt-Name
                    DATABUTTONS.Butt-Handle = DBUTTONS.Butt-Handle
                    DATABUTTONS.Butt-Label = DBUTTONS.Butt-Label
                    DATABUTTONS.Butt-Type = DBUTTONS.Butt-Type
                    DATABUTTONS.Butt-ROW = IF ColCount <= 4 THEN (IF DataCount <= 6 THEN RectDRow1 + (DataCount * Btn_Name:Height)                       
                                                                  ELSE RectDRow1 + ((DataCount - 6) * Btn_Name:Height))
                                           ELSE IF ColCount <= 8 THEN (IF DataCount <= 6 THEN RectDRow1 + (DataCount * Btn_Name:Height + 1)                       
                                                                       ELSE RectDRow1 + ((DataCount - 6) * Btn_Name:Height + 1))
                                                ELSE (IF DataCount <= 6 THEN RectDRow1 + (DataCount * Btn_Name:Height + 2)                       
                                                                        ELSE RectDRow1 + ((DataCount - 6) * Btn_Name:Height + 2)).
                    DATABUTTONS.Butt-COL = IF DataCount <= 6 THEN RectDCol1 + ((RECT-DATA:WIDTH / 2) - Btn_Name:Width) / 2
                                           ELSE RectDCol1 + ((RECT-DATA:WIDTH ) - Btn_Name:Width) / 2 + 6.
            
        ASSIGN Btn_Name:ROW = DATABUTTONS.Butt-ROW
               Btn_Name:COL = DATABUTTONS.Butt-COL
               Btn_Name:SELECTABLE = TRUE
               cmb-Sort:LIST-ITEMS = cmb-Sort:LIST-ITEMS + "," + Btn_Name:LABEL
               cmb-Sort:SCREEN-VALUE = "Asc.".
                                      
        run reposition_data.

   END.
    
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OutTo_COLS MAIN-FRAME 
PROCEDURE OutTo_COLS :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER Btn_Name  AS  HANDLE NO-UNDO.
DEF INPUT PARAMETER Butt-Pos    AS INTEGER  NO-UNDO.
DEF INPUT PARAMETER   IniRow      AS DEC      NO-UNDO.   
DEF INPUT PARAMETER   IniCol      AS DEC      NO-UNDO.
DEF VAR SortString  AS  CHAR    NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    Assign  ColCount = ColCount + 1.
    
    
    IF ColCount = 5 THEN do:
                    ASSIGN RECT-ROW:ROW = RECT-ROW:ROW + 1
                           RECT-DATA:ROW = RECT-DATA:ROW + 1  
                           TXT-ROW:ROW = TXT-ROW:ROW + 1
                           TXT-DATA:ROW = TXT-DATA:ROW + 1
                           RECT-COL:HEIGHT = RECT-COL:HEIGHT + 1
                           RectFlag = "TwoROWS".
                                             
                    IF DataCount > 0 THEN RUN Shift_Data(1).
                    IF RowCount > 0 THEN RUN Shift_ROWS(1).        
               END. /* ColCount = 5 */
               ELSE
                   IF ColCount >= 9 THEN DO:
                      MESSAGE "Cannot Accept more than '8' COL fields".
                      ASSIGN Btn_Name:Row = IniRow
                               Btn_Name:Col = IniCoL.
                               COLCount = COLCount - 1.
                      RETURN NO-APPLY.                  
                   END. /* ColCount = 9 */
                   
                   
    FIND FIRST COLBUTTONS WHERE COLBUTTONS.Butt-Name = Btn_Name:Name NO-LOCK NO-ERROR.
    IF AVAILABLE COLBUTTONS THEN DO:
        MESSAGE "Button Already exists !" VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
    END.       


    FIND FIRST CRBUTTONS WHERE CRBUTTONS.Butt-Name = Btn_Name:Name NO-LOCK NO-ERROR.
    IF AVAILABLE CRBUTTONS THEN DO:
         CREATE COLBUTTONS.
              ASSIGN COLBUTTONS.Butt-Numb = ColCount
                     COLBUTTONS.Butt-Name = CRBUTTONS.Butt-Name
                     COLBUTTONS.Butt-Handle = CRBUTTONS.Butt-Handle
                     COLBUTTONS.Butt-Label = CRBUTTONS.Butt-Label
                     COLBUTTONS.Butt-Type = CRBUTTONS.Butt-Type
                     COLBUTTONS.Butt-ROW = IF ColCount <= 4 THEN (RECT-Col:Height / 2) - (Btn_Name:Height / 2) + RECT-Col:row + 0.2 ELSE
                                          (IF ColCount = 5 THEN (RECT-Col:Height / 2) - (Btn_Name:Height / 2) + RECT-Col:row + 1 ELSE
                                          (RECT-Col:Height / 2) - (Btn_Name:Height) + RECT-Col:row + 1.6)  
                                          /*(IF ColCount <= 8 THEN (RECT-Col:Height / 2) - (Btn_Name:Height) + RECT-Col:row + 1.6 ELSE
                                          (IF ColCount = 9 THEN (RECT-Col:Height / 2) - (Btn_Name:Height) + RECT-Col:row + 2.9 ELSE
                                          (RECT-Col:Height / 2) - (Btn_Name:Height) + RECT-Col:row + 2.2))) */
                     COLBUTTONS.Butt-COL = IF ColCount <= 4 THEN RectCCol1 + (ColCount - 1 ) * (Btn_Name:Width) + ColCount ELSE
                                           IF ColCount <= 8 THEN RectCCol1 + (ColCount - 5 ) * (Btn_Name:Width) + ColCount - 4 ELSE
                                              RectCCol1 + (ColCount - 9 ) * (Btn_Name:Width) + ColCount - 8.
                                                 
             ASSIGN FL-SortBy:SCREEN-VALUE = "Sort Cols " + Btn_Name:LABEL + " By :".
                
            /* Create SORTORDER record on End-Move if it is not already created */
             FIND FIRST SORTORDER WHERE SORTORDER.Butt-Name = Btn_Name:LABEL NO-LOCK NO-ERROR.
             IF NOT AVAILABLE SORTORDER THEN DO:
                   CREATE SORTORDER.
                       ASSIGN SORTORDER.Butt-Name = Btn_Name:LABEL
                              SORTORDER.Sort-Option = "Asc."
                              SORTORDER.Compute-Sub = "1".
                                  
              END.
           
              ASSIGN SortString = FL-SORTBY:SCREEN-VALUE + " " + SORTORDER.Sort-Option.
                     SEL-SORT:ADD-FIRST(SortString).

              
              ASSIGN Btn_Name:ROW = COLBUTTONS.Butt-ROW
                     Btn_Name:COL = COLBUTTONS.Butt-COL
                     Btn_Name:SELECTABLE = TRUE.
                   
                                                          
               ASSIGN RectCRow2 = RECT-COL:ROW + 3.8.
                                            
           
                RUN REPOSITION_COLS.   
           
         END. /* If available */
         
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OutTo_ROWS MAIN-FRAME 
PROCEDURE OutTo_ROWS :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER  Btn_Name   AS  HANDLE NO-UNDO.
DEF INPUT PARAMETER   Butt-Pos    AS INTEGER  NO-UNDO.
DEF INPUT PARAMETER   IniRow      AS DEC      NO-UNDO.   
DEF INPUT PARAMETER   IniCol      AS DEC      NO-UNDO.
DEF VAR SortString  AS  CHAR    NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    Assign  RowCount = RowCount + 1
            Btn_Name:SELECTABLE = TRUE.
    
    IF RowCount = 6 THEN
           /* ASSIGN Rect-Row:HEIGHT = Rect-ROW:HEIGHT + 1
                   Rect-DATA:HEIGHT = Rect-DATA:HEIGHT + 1.*/
          .         
    ELSE IF RowCount >= 8 THEN DO:
                MESSAGE "Cannot Accept more than '7' rows".
                ASSIGN Btn_Name:Row = IniRow
                       Btn_Name:Col = IniCoL.
                       RowCount = RowCount - 1.
                RETURN NO-APPLY.    
     END.  

     
    FIND FIRST ROWBUTTONS WHERE ROWBUTTONS.Butt-Name = Btn_Name:Name NO-LOCK NO-ERROR.
    IF AVAILABLE ROWBUTTONS THEN DO:
        MESSAGE "Button Already exists !" VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
    END.       
    FIND FIRST CRBUTTONS WHERE CRBUTTONS.Butt-Name = Btn_Name:Name NO-LOCK NO-ERROR.
    IF AVAILABLE CRBUTTONS THEN DO:
         CREATE ROWBUTTONS.
             ASSIGN ROWBUTTONS.Butt-Numb = RowCount
                    ROWBUTTONS.Butt-Name = CRBUTTONS.Butt-Name
                    ROWBUTTONS.Butt-Handle = CRBUTTONS.Butt-Handle 
                    ROWBUTTONS.Butt-Label = CRBUTTONS.Butt-Label
                    ROWBUTTONS.Butt-Type = CRBUTTONS.Butt-Type
                    ROWBUTTONS.Butt-ROW = IF ColCount <= 4 THEN ((RowCount - 1) * Btn_Name:Height) + RectRRow1 + 1 
                                          ELSE IF ColCount <= 8 THEN ((RowCount - 1) * Btn_Name:Height) + RectRRow1 + 2
                                               ELSE ((RowCount - 1) * Btn_Name:Height) + RectRRow1 + 3.
                    ROWBUTTONS.Butt-COL = RectRCol1 + 1.6.
     
      ASSIGN FL-SortBy:SCREEN-VALUE = "Sort Rows " + Btn_Name:LABEL + " By :".                         
     /* Create SORTORDER record on End-Move if it is not already created */                              
     FIND FIRST SORTORDER WHERE SORTORDER.Butt-Name = Btn_Name:LABEL NO-LOCK NO-ERROR.
     IF NOT AVAILABLE SORTORDER THEN DO:
          CREATE SORTORDER.
              ASSIGN SORTORDER.Butt-Name = Btn_Name:LABEL
                     SORTORDER.Sort-Option = "Asc."
                     SORTORDER.Compute-Sub = "1".
                                          
          
     END.    
      ASSIGN SortString = FL-SORTBY:SCREEN-VALUE + " " + SORTORDER.Sort-Option.
          SEL-SORT:ADD-FIRST(SortString).                                                        
     
     ASSIGN Btn_Name:ROW = ROWBUTTONS.Butt-ROW
            Btn_Name:COL = ROWBUTTONS.Butt-COL
            EndPos = "RowsRect".
            
      /* DELETE CRBUTTONS. */
      
      RUN REPOSITION_ROWS.
      
   END.
                 
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Process_DataSel MAIN-FRAME 
PROCEDURE Process_DataSel :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER   Btn_Name    AS HANDLE   NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN FL-Percent:SCREEN-VALUE = Btn_Name:LABEL. 
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Process_DTEndMove MAIN-FRAME 
PROCEDURE Process_DTEndMove :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER   Btn_Name    AS HANDLE   NO-UNDO.
DEF INPUT PARAMETER   Butt-Pos    AS INTEGER  NO-UNDO.
DEF INPUT PARAMETER   IniRow      AS DEC      NO-UNDO.   
DEF INPUT PARAMETER   IniCol      AS DEC      NO-UNDO.
DEF VAR STRINGONE                 AS CHAR     NO-UNDO.  
DEF VAR STRINGTWO                 AS CHAR     NO-UNDO.
DEF VAR STRINGTHREE               AS CHAR     NO-UNDO.
DEF VAR StringIndex               AS INT      NO-UNDO.
DEF VAR SORTInd                   AS INT      NO-UNDO.
DEF VAR TEMPLABEL                 AS CHAR     NO-UNDO.
DEF VAR Butt_Name                 AS HANDLE   NO-UNDO.  
DEF VAR K                         AS INT      NO-UNDO.        


def var tempname as handle no-undo.
def var temppos as integer no-undo.
def var temprow as dec no-undo.
def var tempcol as dec no-undo.
def var percpos as int no-undo.

RUN Get_EndPos ( Btn_Name:Handle, OUTPUT EndPos).

DO WITH FRAME MAIN-FRAME:
  
    IF StartPos = "OutSide" AND EndPos = "DataRect" THEN DO:
         ASSIGN DataCount = DataCount + 1.
               
        FIND FIRST DBUTTONS WHERE DBUTTONS.Butt-Name = Btn_Name:Name NO-LOCK NO-ERROR.
        IF AVAILABLE DBUTTONS THEN DO:
            CREATE DATABUTTONS.
                ASSIGN DATABUTTONS.Butt-Numb = DataCount
                       DATABUTTONS.Butt-Name = DBUTTONS.Butt-Name
                       DATABUTTONS.Butt-Handle = DBUTTONS.Butt-Handle
                       DATABUTTONS.Butt-Label = DBUTTONS.Butt-Label
                       DATABUTTONS.Butt-Type = DBUTTONS.Butt-Type
                       DATABUTTONS.Butt-ROW = IF ColCount <= 4 THEN (IF DataCount <= 6 THEN RectDRow1 + (DataCount * Btn_Name:Height)                       
                                                                     ELSE RectDRow1 + ((DataCount - 6) * Btn_Name:Height))
                                              ELSE IF ColCount <= 8 THEN (IF DataCount <= 6 THEN RectDRow1 + (DataCount * Btn_Name:Height + 1)                       
                                                                          ELSE RectDRow1 + ((DataCount - 6) * Btn_Name:Height + 1))
                                                   ELSE (IF DataCount <= 6 THEN RectDRow1 + (DataCount * Btn_Name:Height + 2)                       
                                                                          ELSE RectDRow1 + ((DataCount - 6) * Btn_Name:Height + 2)).

                       DATABUTTONS.Butt-COL = IF DataCount <= 6 THEN RectDCol1 + ((RECT-DATA:WIDTH / 2) - Btn_Name:Width) / 2
                                              ELSE RectDCol1 + ((RECT-DATA:WIDTH ) - Btn_Name:Width) / 2 + 6.
            
             ASSIGN Btn_Name:ROW = DATABUTTONS.Butt-ROW
                    Btn_Name:COL = DATABUTTONS.Butt-COL
                    Btn_Name:SELECTABLE = TRUE
                    cmb-Sort:LIST-ITEMS = cmb-Sort:LIST-ITEMS + "," + Btn_Name:LABEL
                    cmb-Sort:SCREEN-VALUE = "Asc.".
                                      
      
        END.
    END.
     ELSE IF StartPos = "DataRect" AND (EndPos = "Outside" 
                  OR EndPos = "ColsRect" OR EndPos = "RowsRect" OR EndPos = "DataRect") THEN DO:
              ASSIGN   Btn_Name:Row = IniRow
                           Btn_Name:Col = IniCoL
                           Btn_Name:SELECTABLE = FALSE
                           DataCount = DataCount - 1.
                        
                FIND FIRST DATABUTTONS WHERE DATABUTTONS.Butt-Name = Btn_Name:Name NO-LOCK NO-ERROR. 
                IF AVAILABLE DATABUTTONS THEN DO:
                    ASSIGN temppos = DATABUTTONS.Butt-Numb.
                    DELETE DATABUTTONS.  
                END.
                /*FOR EACH DATABUTTONS WHERE DATABUTTONS.Butt-Numb > temppos NO-LOCK:
                    ASSIGN DATABUTTONS.Butt-Numb = DATABUTTONS.Butt-Numb - 1.
                END.*/
                RUN Reposition_Data.
                /*IF DataCount = 5 AND RowCount <= 5 THEN
                   ASSIGN Rect-Row:HEIGHT = Rect-ROW:HEIGHT - 1
                          Rect-DATA:HEIGHT = Rect-DATA:HEIGHT - 1
                          RectDRow2 = RectDRow2 - 1.*/
                
                
                /********** Delete PERCENTOF entries ************/ 
                FIND FIRST PERCENTOF WHERE PERCENTOF.Perc-Label = Btn_Name:LABEL NO-LOCK NO-ERROR.
                IF AVAILABLE PERCENTOF THEN
                    DELETE PERCENTOF.
                ASSIGN STRINGONE = Btn_Name:LABEL + "-% OF Total"
                       STRINGTWO = Btn_Name:LABEL + "-% OF ROW"
                       STRINGTHREE = Btn_Name:LABEL + "-% OF COL".
                       
                    
                IF SEL-PERCENT:LOOKUP(STRINGONE) <> 0 OR SEL-PERCENT:LOOKUP(STRINGTWO) <> 0 
                        OR SEL-PERCENT:LOOKUP(STRINGTHREE) <> 0 THEN DO:
                      ASSIGN StringIndex = IF SEL-PERCENT:LOOKUP(STRINGONE) <> 0 THEN SEL-PERCENT:LOOKUP(STRINGONE)
                                           ELSE IF SEL-PERCENT:LOOKUP(STRINGTWO) <> 0 THEN SEL-PERCENT:LOOKUP(STRINGTWO)
                                               ELSE SEL-PERCENT:LOOKUP(STRINGTHREE).
                          
                      SEL-PERCENT:DELETE(StringIndex).
                      
                END.
                
                /************** Delete cmb-Sort entries and correct SORTORDER Entries *********/
                ASSIGN SORTInd = cmb-Sort:LOOKUP(Btn_Name:Label).
                cmb-Sort:DELETE(SORTInd).
                ASSIGN cmb-Sort:SCREEN-VALUE = "Asc.".
                FIND FIRST SORTORDER WHERE SORTORDER.Sort-Option = Btn_Name:Label NO-LOCK NO-ERROR.
                IF AVAILABLE SORTORDER THEN
                    ASSIGN SORTORDER.Sort-Option = "Asc.".
                
                DO K = 1 TO SEL-SORT:NUM-ITEMS:             /* Delete Corresponding value */
                    IF ENTRY(6,SEL-SORT:ENTRY(K)," ") = ENTRY(1,Btn_Name:Label," ") THEN DO:
                         SEL-SORT:REPLACE(ENTRY(1,SEL-SORT:ENTRY(K)," ") + " " + ENTRY(2,SEL-SORT:ENTRY(K)," ") + " "
                                        + ENTRY(3,SEL-SORT:ENTRY(K)," ") + " " + ENTRY(4,SEL-SORT:ENTRY(K)," ") + " "
                                        + ENTRY(5,SEL-SORT:ENTRY(K)," ") + " " + "Asc.",K).
                    END.
                END.
                
                /****************** Delete related Percent buttons. *****************************/
                            
                 ASSIGN TEMPLABEL = "% " + Btn_Name:Label.
                 FIND FIRST DATABUTTONS WHERE DATABUTTONS.Butt-Label = TEMPLABEL NO-LOCK NO-ERROR.
                 IF AVAILABLE DATABUTTONS THEN DO:
                    ASSIGN Butt_Name = DATABUTTONS.Butt-Handle
                           percpos = DATABUTTONS.Butt-Numb. 
                    DELETE DATABUTTONS.
                    FIND FIRST DBUTTONS WHERE DBUTTONS.Butt-Handle = Butt_Name NO-LOCK NO-ERROR.
                    IF AVAILABLE DBUTTONS THEN
                        DELETE DBUTTONS.
                    
                    DELETE WIDGET Butt_Name.
                    ASSIGN DataCount = DataCount - 1.
                           /*Num_ButtD2 = Num_ButtD2 - 1.*/
                    
                          
                    FOR EACH DATABUTTONS NO-LOCK:
                        IF DATABUTTONS.Butt-Numb > percpos THEN
                            ASSIGN DATABUTTONS.Butt-Numb = DATABUTTONS.Butt-Numb - 2.
                        ELSE IF DATABUTTONS.Butt-Numb > temppos THEN
                                ASSIGN DATABUTTONS.Butt-Numb = DATABUTTONS.Butt-Numb - 1.
                    END.
                    FOR EACH DBUTTONS NO-LOCK:
                       ASSIGN DBUTTONS.Butt-Numb = DBUTTONS.Butt-Numb - 1.
                    END.
                    
                 END. 
                 ELSE DO:
                    FOR EACH DATABUTTONS WHERE DATABUTTONS.Butt-Numb > temppos NO-LOCK:
                        ASSIGN DATABUTTONS.Butt-Numb = DATABUTTONS.Butt-Numb - 1.
                    END.
                 END.   
                RUN Reposition_Data.
          END.

               ELSE IF StartPos = "Outside" AND (EndPos = "Outside" 
                             OR EndPos = "ColsRect" OR EndPos = "RowsRect") THEN DO:
                             ASSIGN   Btn_Name:Row = IniRow
                                      Btn_Name:Col = IniCoL.
                             
                          END.
   

          
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Process_EndMove MAIN-FRAME 
PROCEDURE Process_EndMove :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
--------------------------------------------------------------------------------*/
DEF INPUT PARAMETER   Btn_Name    AS HANDLE   NO-UNDO.
DEF INPUT PARAMETER   Butt-Pos    AS INTEGER  NO-UNDO.
DEF INPUT PARAMETER   IniRow      AS DEC      NO-UNDO.   
DEF INPUT PARAMETER   IniCol      AS DEC      NO-UNDO.

DEF VAR SortString  AS  CHAR    NO-UNDO.
DEF VAR I           AS  INT     NO-UNDO.    

def var tempname as handle no-undo.
def var temppos as integer no-undo.
def var temprow as dec no-undo.
def var tempcol as dec no-undo.


RUN Get_EndPos ( Btn_Name:Handle, OUTPUT EndPos).

DO WITH FRAME MAIN-FRAME:
    IF StartPos = "OutSide" AND EndPos = "ColsRect" THEN DO:
        RUN OutTo_COLS(Btn_Name,Butt-Pos,IniROW,IniCOL).
        
    END. 
    ELSE 
       IF StartPos = "ColsRect" AND (EndPos = "Outside" OR EndPos = "DataRect" OR EndPos = "ColsRect") THEN DO:
            RUN COLS_ToOut(Btn_Name,Butt-Pos,IniROW,IniCol).
                
        END.
        ELSE
            IF StartPos = "OutSide" AND EndPos = "RowsRect" THEN DO:
                RUN OutTo_ROWS(Btn_Name,Butt-Pos,IniROW,IniCOL).
               
              END.
              ELSE IF StartPos = "RowsRect" AND (EndPos = "Outside" OR EndPos = "DataRect" OR EndPos = "RowsRect")THEN DO:
                       RUN ROWS_ToOut(Btn_Name,Butt-Pos,IniROW,IniCOL). 
                      
          END.
          ELSE 
             IF StartPos = "ColsRect" AND EndPos = "RowsRect" THEN DO:
                  RUN COLS_ToROWS(Btn_Name,Butt-Pos,IniROW,IniCOL).
                        
                END.
                ELSE 
                    IF StartPos = "RowsRect" AND EndPos = "ColsRect" THEN DO:
                        RUN ROWS_ToCOLS(Btn_Name,Butt-Pos,IniROW,IniCOL).
                           

                    END.
                    ELSE IF StartPos = "OutSide" AND ( EndPos = "OutSide" OR EndPos = "DataRect" )THEN DO:
                            ASSIGN  Btn_Name:Row = IniRow
                                    Btn_Name:Col = IniCoL.

                        END.
 
END.



END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Process_Percent MAIN-FRAME 
PROCEDURE Process_Percent :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR I AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
DO I = 1 TO Num_ButtD:
    IF ENTRY(4,ENTRY(I,pData),";") <> "" AND ENTRY(3,ENTRY(I,pData),";") = "Y"  THEN DO:
        FIND FIRST PERCENTOF WHERE PERCENTOF.Perc-Label = ENTRY(1,ENTRY(I,pData),";") NO-LOCK NO-ERROR.
        IF NOT AVAILABLE PERCENTOF THEN DO:
            CREATE PERCENTOF.
                ASSIGN PERCENTOF.Perc-Label = ENTRY(1,ENTRY(I,pData),";")
                       PERCENTOF.Perc-Option = ENTRY(4,ENTRY(I,pData),";").
            SEL-PERCENT:ADD-FIRST(PERCENTOF.Perc-Label + "-% OF " + PERCENTOF.Perc-Option).
        END.
    END.
END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Process_SavedPerc MAIN-FRAME 
PROCEDURE Process_SavedPerc :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DEF VAR I       AS INT  NO-UNDO.
DEF VAR PERCLAB AS CHAR NO-UNDO.



DO WITH FRAME MAIN-FRAME:
    DO I = 1 TO SEL-Percent:NUM-ITEMS:
        ASSIGN PERCLAB = "% " + ENTRY(1,SEL-Percent:ENTRY(I),"-")
               Num_ButtD = Num_ButtD + 1
               Num_ButtD2 = Num_ButtD2 + 1.
               
          CREATE DBUTTONS.
              ASSIGN DBUTTONS.Butt-Numb = Num_ButtD + Num_ButtD2 + 1
                     DBUTTONS.Butt-Name = "BUTTOND" + STRING(Num_ButtD + Num_ButtD2) 
                     DBUTTONS.Butt-Label = PERCLAB
                     DBUTTONS.Butt-Type = "%"
                     DBUTTONS.Butt-ROW = 8 
                     DBUTTONS.Butt-COL = 10.
                                 
         CREATE BUTTON Btn1
              ASSIGN ROW = 8 
                     COL = 10
                     LABEL = PERCLAB
                     FRAME = FRAME MAIN-FRAME:HANDLE
                     SENSITIVE = TRUE
                     VISIBLE = TRUE
                     MOVABLE = FALSE
                     SELECTABLE = FALSE
                     FONT = 1
                     WIDTH = 16
                     HEIGHT = 1.19
                     NAME = "BUTTOND" + STRING(Num_ButtD)
                 TRIGGERS:
                      ON CHOOSE, selection DO:
                         DO WITH FRAME MAIN-FRAME:
                            DELETE WIDGET BTN1.
                            /*ASSIGN FL-Percent:SCREEN-VALUE = ENTRY(2,Btn1:Label," "). 
                            MESSAGE FL-Percent:SCREEN-VALUE.*/
                         END.
                      END.
                   END TRIGGERS.
                     
         ASSIGN DBUTTONS.Butt-HANDLE = Btn1
                k = k + 0.19
                DATACOUNT = DATACOUNT + 1.
                  
                
        CREATE DATABUTTONS.
               ASSIGN DATABUTTONS.Butt-Numb = DataCount
                      DATABUTTONS.Butt-Name = DBUTTONS.Butt-Name
                      DATABUTTONS.Butt-Handle = DBUTTONS.Butt-Handle
                      DATABUTTONS.Butt-Label = DBUTTONS.Butt-Label
                      DATABUTTONS.Butt-Type = DBUTTONS.Butt-Type
                      DATABUTTONS.Butt-ROW = 8 
                      DATABUTTONS.Butt-COL = 10.
                   
               ASSIGN BTN1:ROW = DATABUTTONS.Butt-ROW
                      BTN1:COL = DATABUTTONS.Butt-COL.
                      
       run reposition_data.

  
end.

END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PROCESS_SEL MAIN-FRAME 
PROCEDURE PROCESS_SEL :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER   Btn_Name    AS HANDLE   NO-UNDO.

DEF VAR K        AS INT  NO-UNDO.


DO WITH FRAME MAIN-FRAME:
    ASSIGN FL-SortBy:SCREEN-VALUE = "Sort " + Btn_Name:LABEL + " By :".
    FIND FIRST SORTORDER WHERE SORTORDER.Butt-Name = Btn_Name:Label NO-LOCK NO-ERROR.
      IF AVAILABLE SORTORDER THEN DO:
          IF SORTORDER.Compute-Sub = "2" THEN 
                    ASSIGN TGL-SubTot:SCREEN-VALUE = "yes".
          ELSE 
                    ASSIGN TGL-SubTot:SCREEN-VALUE = "NO".
      
      END.
    
    DO K = 1 TO SEL-SORT:NUM-ITEMS:             
        IF ENTRY(3,SEL-SORT:ENTRY(K)," ") = Btn_Name:Label THEN DO:
            IF NUM-ENTRIES(SEL-SORT:ENTRY(K)," ") = 6 THEN
               ASSIGN  Cmb-Sort:SCREEN-VALUE = ENTRY(6,SEL-SORT:ENTRY(K)," ").
            ELSE 
               ASSIGN  Cmb-Sort:SCREEN-VALUE = ENTRY(6,SEL-SORT:ENTRY(K)," ") + " " + ENTRY(7,SEL-SORT:ENTRY(K)," "). 
        END.
    END.


   
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Process_SortOrder MAIN-FRAME 
PROCEDURE Process_SortOrder :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR I       AS  INT NO-UNDO.
DEF VAR J       AS  INT NO-UNDO.
DEF VAR K       AS  INT NO-UNDO.
DEF VAR FOUND   AS  LOG NO-UNDO.

DO WITH FRAME MAIN-FRAME:
DO I = 1 TO Num_Butt:
    FIND FIRST SORTORDER WHERE SORTORDER.Butt-Name = ENTRY(1,ENTRY(I,pButtons),";") NO-LOCK NO-ERROR.
    IF NOT AVAILABLE SORTORDER THEN DO:
    CREATE SORTORDER.
           ASSIGN SORTORDER.Butt-Name = ENTRY(1,ENTRY(I,pButtons),";")
                  SORTORDER.Sort-Option = ENTRY(4,ENTRY(I,pButtons),";")
                  SORTORDER.Compute-Sub =  IF ENTRY(5,ENTRY(I,pButtons),";") = "" THEN "1" 
                                           ELSE ENTRY(5,ENTRY(I,pButtons),";").
    END.
   
   DO K = 1 TO SEL-SORT:NUM-ITEMS:
         IF ENTRY(3,SEL-SORT:ENTRY(K)," ") = ENTRY(1,ENTRY(I,pButtons),";") THEN DO:
              FIND FIRST DATABUTTONS WHERE DATABUTTONS.Butt-Type = ENTRY(4,ENTRY(I,pButtons),";") NO-LOCK NO-ERROR.
              IF AVAILABLE DATABUTTONS THEN DO:   
                    SEL-SORT:REPLACE(ENTRY(1,SEL-SORT:ENTRY(K)," ") + " " + ENTRY(2,SEL-SORT:ENTRY(K)," ") + " "
                                    + ENTRY(3,SEL-SORT:ENTRY(K)," ") + " " + ENTRY(4,SEL-SORT:ENTRY(K)," ") + " "
                                    + ENTRY(5,SEL-SORT:ENTRY(K)," ") + " " + DATABUTTONS.Butt-Label,K).
                    
                    FIND FIRST SORTORDER WHERE SORTORDER.Butt-Name = ENTRY(1,ENTRY(I,pButtons),";") NO-LOCK NO-ERROR.
                    IF AVAILABLE SORTORDER THEN
                        ASSIGN SORTORDER.Sort-Option = DATABUTTONS.Butt-Type.
              END. 
         END.
  END.
  
        
        
        /*ASSIGN FOUND = NO.
        DO J = 1 TO Num_ButtD:
            IF ENTRY(1,ENTRY(I,pData),";") = ENTRY(4,ENTRY(I,pButtons),";") THEN
                ASSIGN FOUND = YES.
        END.
        IF FOUND = YES THEN DO:
             /* CHANGE CORRESPONDING SORTORDER record */
             FIND FIRST SORTORDER WHERE SORTORDER.Butt-Name = ENTRY(1,ENTRY(I,pButtons),";") NO-LOCK NO-ERROR.
             IF AVAILABLE SORTORDER THEN do:
                message "yes".
                    ASSIGN SORTORDER.Sort-Option = ENTRY(4,ENTRY(I,pButtons),";").
             end.
             DO K = 1 TO SEL-SORT:NUM-ITEMS:
                   IF ENTRY(3,SEL-SORT:ENTRY(K)," ") = ENTRY(1,ENTRY(I,pButtons),";") THEN DO:
                          FIND FIRST DATABUTTONS WHERE DATABUTTONS.Butt-Type = ENTRY(4,ENTRY(I,pButtons),";") NO-LOCK NO-ERROR.
                       IF AVAILABLE DATABUTTONS THEN DO:   
                          SEL-SORT:REPLACE(ENTRY(1,SEL-SORT:ENTRY(K)," ") + " " + ENTRY(2,SEL-SORT:ENTRY(K)," ") + " "
                                         + ENTRY(3,SEL-SORT:ENTRY(K)," ") + " " + ENTRY(4,SEL-SORT:ENTRY(K)," ") + " "
                                         + ENTRY(5,SEL-SORT:ENTRY(K)," ") + " " + DATABUTTONS.Butt-Label,K).
                       END.
                   END.
             END.
        
        END.
        ELSE MESSAGE "Some Sort-Option entries do not match corresponding Data Buttons." VIEW-AS ALERT-BOX INFORMATION. */
    
END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Process_StMove MAIN-FRAME 
PROCEDURE Process_StMove :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------------------------*/

DEF INPUT PARAMETER   Btn_Name    AS HANDLE   NO-UNDO.

RUN Get_StartPos (Btn_Name:Handle, OUTPUT StartPos).

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Process_SubTotal MAIN-FRAME 
PROCEDURE Process_SubTotal :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR I   AS  INT NO-UNDO.

DO I = 1 TO Num_Butt:
    FIND FIRST SORTORDER WHERE SORTORDER.Butt-Name = ENTRY(1,ENTRY(I,pButtons),";") NO-LOCK NO-ERROR.
    IF AVAILABLE SORTORDER THEN
        ASSIGN SORTORDER.Compute-Sub = ENTRY(5,ENTRY(I,pButtons),";").
    
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Reposition_Cols MAIN-FRAME 
PROCEDURE Reposition_Cols :
/*------------------------------------------------------------------------------
  Purpose:  Reposition the buttons in the columns rectangle   
  Parameters:  <none>
  Notes:       
--------------------------------------------------------------------------------*/
DEF VAR BtnWidth    AS  DEC NO-UNDO.
DEF VAR BegRow      AS  DEC NO-UNDO.

ASSIGN BtnWidth = 17
       BegRow = 6.35.
       
FOR EACH COLBUTTONS NO-LOCK:
    
  IF COLBUTTONS.Butt-Numb <= 4 THEN DO:
     ASSIGN COLBUTTONS.Butt-ROW = BegRow
            COLBUTTONS.Butt-COL = COLBUTTONS.Butt-Numb * BtnWidth - 11.
  END.
  ELSE IF COLBUTTONS.Butt-Numb <= 8 THEN DO:
          ASSIGN COLBUTTONS.Butt-ROW = BegRow + 1.25
                 COLBUTTONS.Butt-COL = (COLBUTTONS.Butt-Numb - 4) * BtnWidth - 11.

       END.
       ELSE DO:
            ASSIGN COLBUTTONS.Butt-ROW = BegRow + 2.55
                   COLBUTTONS.Butt-COL = (COLBUTTONS.Butt-Numb - 8) * BtnWidth - 11.
       END.  
       
  ASSIGN COLBUTTONS.BUTT-HANDLE:ROW = COLBUTTONS.Butt-ROW
         COLBUTTONS.BUTT-HANDLE:COL = COLBUTTONS.Butt-COL.
  
END.






/*DEF INPUT PARAMETER BtnNumber   AS   INTEGER  NO-UNDO.
DEF INPUT PARAMETER BtnROW      AS   DEC      NO-UNDO.
DEF INPUT PARAMETER BtnCOL      AS   DEC      NO-UNDO.

DEF VAR  I         AS   INT     NO-UNDO. 


DO WITH FRAME MAIN-FRAME:
    
    FOR EACH COLBUTTONS NO-LOCK:
        message BtnNumber.
        IF COLBUTTONS.Butt-Numb >= BtnNumber then do:
           ASSIGN COLBUTTONS.Butt-Numb = COLBUTTONS.Butt-Numb - 1
                  COLBUTTONS.Butt-ROW = Butt-ROW
                  COLBUTTONS.Butt-COL = Butt-COL - 16                                /* Button-width + 1 */
                  COLBUTTONS.BUTT-HANDLE:COL = COLBUTTONS.BUTT-COL.
        end.             
        
    END.
END. */

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Reposition_Data MAIN-FRAME 
PROCEDURE Reposition_Data :
/*------------------------------------------------------------------------------
  Purpose:  reposition the buttons in the data rectangle   
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR BtnDiff    AS  DEC NO-UNDO.
DEF VAR BegRow      AS  DEC NO-UNDO.
DEF VAR FirstCOL      AS  DEC NO-UNDO.

IF RectFlag = "OneROW" THEN
    ASSIGN BtnDiff = 1.2
           BegRow = 8.1
           FirstCOL = 29.5.
ELSE IF RectFlag = "TwoROWS" THEN
           ASSIGN BtnDiff = 1.2
                  BegRow = 9.1
                  FirstCOL = 29.5.
     ELSE  ASSIGN BtnDiff = 1.2
           BegRow = 10.1
           FirstCOL = 29.5.
  
       
FOR EACH DATABUTTONS NO-LOCK:
   
  IF DATABUTTONS.Butt-Numb <= 6 THEN DO:
     ASSIGN DATABUTTONS.Butt-ROW = DATABUTTONS.Butt-Numb * BtnDiff + BegRow.
            DATABUTTONS.Butt-COL = FirstCOL.
  END.
  ELSE DO:
     ASSIGN DATABUTTONS.Butt-ROW = DATABUTTONS.Butt-Numb * BtnDiff + BegRow - 7.2.
            DATABUTTONS.Butt-COL = FirstCOL + 18.5.
  END.
       
  ASSIGN DATABUTTONS.BUTT-HANDLE:ROW = DATABUTTONS.Butt-ROW
         DATABUTTONS.BUTT-HANDLE:COL = DATABUTTONS.Butt-COL.
  
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Reposition_Rows MAIN-FRAME 
PROCEDURE Reposition_Rows :
/*------------------------------------------------------------------------------
  Purpose: reposition the buttons in the rows rectangle.    
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------------------------*/
DEF VAR BtnDiff    AS  DEC NO-UNDO.
DEF VAR BegRow      AS  DEC NO-UNDO.

IF RectFlag = "OneROW" THEN
    ASSIGN BtnDiff = 1.2
           BegRow = 7.92.
ELSE IF RectFlag = "TwoROWS" THEN
         ASSIGN BtnDiff = 1.2
                BegRow = 8.92.
     ELSE ASSIGN BtnDiff = 1.2
                 BegRow = 9.92.

       
FOR EACH ROWBUTTONS NO-LOCK:
    
  ASSIGN ROWBUTTONS.Butt-ROW = ROWBUTTONS.Butt-Numb * BtnDiff + BegRow
         ROWBUTTONS.BUTT-HANDLE:ROW = ROWBUTTONS.Butt-ROW.
        
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ROWS_ToCOLS MAIN-FRAME 
PROCEDURE ROWS_ToCOLS :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------------------------*/
DEF INPUT PARAMETER   Btn_Name    AS HANDLE   NO-UNDO.
DEF INPUT PARAMETER   Butt-Pos    AS INTEGER  NO-UNDO.
DEF INPUT PARAMETER   IniRow      AS DEC      NO-UNDO.   
DEF INPUT PARAMETER   IniCol      AS DEC      NO-UNDO.   

def var tempname as handle no-undo.
def var temppos as integer no-undo.
def var temprow as dec no-undo.
def var tempcol as dec no-undo.
DEF VAR SortString AS   CHAR NO-UNDO.
DEF VAR TEMPLABEL  AS   CHAR NO-UNDO.
DEF VAR K          AS   INT  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   Assign  ColCount = ColCount + 1
           RowCount = RowCount - 1.
           
   
   ASSIGN tempname = btn_Name
           temppos = butt-pos
           Temprow = Btn_Name:ROW   
           tempcol = Btn_Name:Col.

   IF ColCount = 5 THEN do:
           ASSIGN RECT-ROW:ROW = RECT-ROW:ROW + 1
                  RECT-DATA:ROW = RECT-DATA:ROW + 1  
                  TXT-ROW:ROW = TXT-ROW:ROW + 1
                  TXT-DATA:ROW = TXT-DATA:ROW + 1
                  RECT-COL:HEIGHT = RECT-COL:HEIGHT + 1
                  RectFlag = "TwoROWS".
                                             
          /*IF DataCount > 0 THEN RUN Shift_Data(1).*/
          IF RowCount > 0 THEN RUN Shift_ROWS(1). 
          RUN REPOSITION_DATA.       
   END. /* ColCount = 5 */
   ELSE
         IF ColCount >= 9 THEN DO:
                  MESSAGE "Cannot Accept more than '8' COL fields".
                  ASSIGN Btn_Name:Row = IniRow
                         Btn_Name:Col = IniCoL
                         COLCount = COLCount - 1
                         RectFlag = "TwoROWS".
                        
                   FIND FIRST ROWBUTTONS WHERE ROWBUTTONS.Butt-Name = Btn_Name:Name NO-LOCK NO-ERROR.
                                   
                  IF AVAILABLE ROWBUTTONS THEN DO:
                       ASSIGN Temppos = ROWBUTTONS.Butt-Numb.
                       DELETE ROWBUTTONS.
                  END.
                  FOR EACH ROWBUTTONS WHERE ROWBUTTONS.Butt-Numb > Temppos NO-LOCK:
                      ASSIGN ROWBUTTONS.Butt-Numb = ROWBUTTONS.Butt-Numb - 1.
                  END.
                  RUN REPOSITION_ROWS.  
                  RETURN NO-APPLY.                  
        END. /* ColCount = 9 */
     
    /*IF RowCount = 6 THEN
            ASSIGN Rect-Row:HEIGHT = Rect-ROW:HEIGHT - 1
                   Rect-DATA:HEIGHT = Rect-DATA:HEIGHT - 1.*/
         
   FIND FIRST ROWBUTTONS WHERE ROWBUTTONS.Butt-Name = Btn_Name:Name NO-LOCK NO-ERROR.
   IF AVAILABLE ROWBUTTONS THEN DO:
        CREATE COLBUTTONS.
             ASSIGN COLBUTTONS.Butt-Numb = ColCount
                    COLBUTTONS.Butt-Name = ROWBUTTONS.Butt-Name
                    COLBUTTONS.Butt-Handle = ROWBUTTONS.Butt-Handle 
                    COLBUTTONS.Butt-Label = ROWBUTTONS.Butt-Label
                    COLBUTTONS.Butt-Type = ROWBUTTONS.Butt-Type
                    COLBUTTONS.Butt-ROW = IF ColCount <= 4 THEN (RECT-Col:Height / 2) - (Btn_Name:Height / 2) + RECT-Col:row + 0.2 ELSE
                                         (IF ColCount = 5 THEN (RECT-Col:Height / 2) - (Btn_Name:Height / 2) + RECT-Col:row + 1 ELSE
                                         (RECT-Col:Height / 2) - (Btn_Name:Height) + RECT-Col:row + 1.6 ) 
                                         /*(IF ColCount <= 8 THEN (RECT-Col:Height / 2) - (Btn_Name:Height) + RECT-Col:row + 1.6 ELSE
                                         (IF ColCount = 9 THEN (RECT-Col:Height / 2) - (Btn_Name:Height) + RECT-Col:row + 2.9 ELSE
                                         (RECT-Col:Height / 2) - (Btn_Name:Height) + RECT-Col:row + 2.2))) */
                    COLBUTTONS.Butt-COL = IF ColCount <= 4 THEN RectCCol1 + (ColCount - 1 ) * (Btn_Name:Width) + ColCount ELSE
                                          IF ColCount <= 8 THEN RectCCol1 + (ColCount - 5 ) * (Btn_Name:Width) + ColCount - 4 ELSE
                                              RectCCol1 + (ColCount - 9 ) * (Btn_Name:Width) + ColCount - 8.
                                         
                                
          ASSIGN Btn_Name:ROW = COLBUTTONS.Butt-ROW
                 Btn_Name:COL = COLBUTTONS.Butt-COL.
           
           
           
         IF AVAILABLE ROWBUTTONS THEN DO:
             ASSIGN Temppos = ROWBUTTONS.Butt-Numb.
             DELETE ROWBUTTONS.
         END.
         FOR EACH ROWBUTTONS WHERE ROWBUTTONS.Butt-Numb > Temppos NO-LOCK:
            ASSIGN ROWBUTTONS.Butt-Numb = ROWBUTTONS.Butt-Numb - 1.
         END.
         
         /* process sort change ... */
         ASSIGN FL-SortBy:SCREEN-VALUE = "Sort Cols " + Btn_Name:LABEL + " By :".
         ASSIGN SortString = FL-SORTBY:SCREEN-VALUE + " " + cmb-Sort:SCREEN-VALUE
                   TEMPLABEL = ENTRY(3,FL-SORTBY:SCREEN-VALUE," "). 
            
            DO K = 1 TO SEL-SORT:NUM-ITEMS:             /* Delete Corresponding value */
                IF ENTRY(3,SEL-SORT:ENTRY(K)," ") = TEMPLABEL THEN DO:
                       SEL-SORT:DELETE(K).
                END.
            END.
                        
            SEL-SORT:ADD-FIRST(SortString).
                 
  
       
      END. 
      RUN REPOSITION_ROWS.
      RUN REPOSITION_COLS.
                                
END.       

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ROWS_ToOut MAIN-FRAME 
PROCEDURE ROWS_ToOut :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER     Btn_Name    AS  HANDLE  NO-UNDO.
DEF INPUT PARAMETER     Butt-Pos    AS INTEGER  NO-UNDO.
DEF INPUT PARAMETER   IniRow      AS DEC      NO-UNDO.   
DEF INPUT PARAMETER   IniCol      AS DEC      NO-UNDO.

def var tempname as handle no-undo.
def var temppos as integer no-undo.
def var temprow as dec no-undo.
def var tempcol as dec no-undo.

DO WITH FRAME MAIN-FRAME:

    ASSIGN tempname = btn_Name
           temppos = butt-pos
           Temprow = Btn_Name:ROW   
           tempcol = Btn_Name:Col.
                
    ASSIGN Btn_Name:Row = IniRow
           Btn_Name:Col = IniCoL
           RowCount = RowCount - 1
           Btn_Name:SELECTABLE = FALSE.
                        
   /* IF RowCount = 6 THEN
            ASSIGN Rect-Row:HEIGHT = Rect-ROW:HEIGHT - 1
                   Rect-DATA:HEIGHT = Rect-DATA:HEIGHT - 1.*/
                   
  /*   IF RowCount = 6 OR ColCount = 8 Then
           ASSIGN  RECT-ROW:ROW = RECT-ROW:ROW - 1.4
                   RECT-DATA:ROW = RECT-DATA:ROW - 1.4  
                   TXT-ROW:ROW = TXT-ROW:ROW - 1.4
                   TXT-DATA:ROW = TXT-DATA:ROW - 1.4
                   RECT-COL:HEIGHT = RECT-COL:HEIGHT - 1.4.*/
                 
                
    /*********** DELETE SORTORDER       ***************/
    FIND FIRST SORTORDER WHERE SORTORDER.Butt-Name = Btn_Name:LABEL NO-LOCK NO-ERROR.
    IF AVAILABLE SORTORDER THEN DO:
         DELETE SORTORDER.   
                    
         DO I = 1 TO SEL-SORT:NUM-ITEMS:
               IF ENTRY(3,SEL-SORT:ENTRY(I)," ") = Btn_Name:LABEL THEN DO:
                       SEL-SORT:DELETE(I).
               END.
         END. 
    END.
    FIND FIRST ROWBUTTONS WHERE ROWBUTTONS.Butt-Name = Btn_Name:Name NO-LOCK NO-ERROR.
                                   
    IF AVAILABLE ROWBUTTONS THEN DO:
         ASSIGN Temppos = ROWBUTTONS.Butt-Numb.
         DELETE ROWBUTTONS.
    END.
    FOR EACH ROWBUTTONS WHERE ROWBUTTONS.Butt-Numb > Temppos NO-LOCK:
        ASSIGN ROWBUTTONS.Butt-Numb = ROWBUTTONS.Butt-Numb - 1.
    END.
                 
    RUN REPOSITION_ROWS.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Shift_Data MAIN-FRAME 
PROCEDURE Shift_Data :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER SNumber AS  INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
FOR EACH DATABUTTONS NO-LOCK:
    ASSIGN DATABUTTONS.Butt-ROW = DATABUTTONS.Butt-ROW + 1
            DATABUTTONS.BUTT-HANDLE:ROW = DATABUTTONS.Butt-ROW.
   
END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Shift_Rows MAIN-FRAME 
PROCEDURE Shift_Rows :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER SNumber AS  INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
FOR EACH ROWBUTTONS NO-LOCK:
    ASSIGN ROWBUTTONS.Butt-ROW = ROWBUTTONS.Butt-ROW + 1
            ROWBUTTONS.BUTT-HANDLE:ROW = ROWBUTTONS.Butt-ROW.
   
END.
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


