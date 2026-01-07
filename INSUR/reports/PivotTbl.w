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
/*------------------------------------------------------------------------
         File: insur\reports\PivotTbl.w
  Description: Joins For Production Reports
  
  Author : Wassim EL-DEEK.
------------------------------------------------------------------------*/

{incl\sysvar.i}
{incl\Dialog.i}
{incl\GetProg.i}


/* ***************************  Definitions  ************************** */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT PARAMETER pProduct            AS      CHAR NO-UNDO.
DEF INPUT PARAMETER pAgent              AS      CHAR NO-UNDO.
DEF INPUT PARAMETER pNetPrem            AS      CHAR NO-UNDO.
DEF OUTPUT PARAMETER FName              AS      CHAR NO-UNDO.
DEF INPUT-OUTPUT PARAMETER IOSettings   AS      CHAR NO-UNDO.
&ELSE
{incl\UIBisRUN.i}
DEF VAR  pProduct   AS      CHAR NO-UNDO.
DEF VAR  pAgent     AS      CHAR NO-UNDO.
DEF VAR  pNetPrem   AS      CHAR NO-UNDO.
DEF VAR  FName      AS      CHAR NO-UNDO.
DEF VAR  IOSettings   AS    CHAR NO-UNDO.
ASSIGN   pProduct = "Product"
         pAgent = "Agent"
         pNetPrem = "Total"
         FName = "PivTbl.txt".
&ENDIF 




/* Local Variable Definitions ---                                       */

DEF VAR Ini-RowPe   AS      DEC     NO-UNDO.
DEF VAR Ini-ColPe   AS      DEC     NO-UNDO.
DEF VAR Ini-RowPR   AS      DEC     NO-UNDO.
DEF VAR Ini-ColPR   AS      DEC     NO-UNDO.
DEF VAR Ini-RowAG   AS      DEC     NO-UNDO.
DEF VAR Ini-ColAG   AS      DEC     NO-UNDO.
DEF VAR Ini-RowPRD  AS      DEC     NO-UNDO.
DEF VAR Ini-ColPRD  AS      DEC     NO-UNDO.
DEF VAR Ini-RowNet  AS      DEC     NO-UNDO.
DEF VAR Ini-ColNet  AS      DEC     NO-UNDO.
DEF VAR Ini-RowNum  AS      DEC     NO-UNDO.
DEF VAR Ini-ColNum  AS      DEC     NO-UNDO.
DEF VAR Ini-RowNet2  AS      DEC     NO-UNDO.
DEF VAR Ini-ColNet2  AS      DEC     NO-UNDO.
DEF VAR Ini-RowNum2  AS      DEC     NO-UNDO.
DEF VAR Ini-ColNum2  AS      DEC     NO-UNDO.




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

DEF VAR Col-Arr     AS      CHAR    NO-UNDO EXTENT  4. 
DEF VAR Row-Arr     AS      CHAR    NO-UNDO EXTENT  4.
DEF VAR Data-Arr    AS      CHAR    NO-UNDO EXTENT  4.

{incl\ExcelDef.i}
DEF VAR LC_Work     AS      CHAR    NO-UNDO.
DEF VAR vPercent    AS      INT     NO-UNDO.
DEF VAR vPercent2   AS      INT     NO-UNDO.
DEF VAR vClose      AS      LOG     NO-UNDO.

DEF TEMP-TABLE SORTORDER
    FIELD Butt-Name   AS  CHAR
    FIELD Sort-Option AS  CHAR
    FIELD Compute-Sub AS  CHAR  
    INDEX Butt-Name   IS UNIQUE PRIMARY Butt-Name ASCENDING.
    
DEF STREAM R-STREAM.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_Close Btn_Cancel Btn_Period Btn_Product ~
Btn_Agent Btn_Production Btn_NetPrem Btn_Number Btn_NetPrem-2 Btn_Number-2 ~
RdSet-Percent RdSet-Numb RdSet-Sort TGL-SubTot 
&Scoped-Define DISPLAYED-OBJECTS RdSet-Percent RdSet-Numb RdSet-Sort ~
TGL-SubTot FL-Net-Prem FL-Numb FL-Sort FL-VAR FL-BY 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-4 RECT-Prem RdSet-Percent FL-Net-Prem 
&Scoped-define List-5 RECT-Sort RECT-Numb RdSet-Numb FL-Numb FL-Sort FL-VAR ~
FL-BY 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Agent 
     LABEL "Agent" 
     SIZE 18.6 BY 1.14
     FONT 1.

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

DEFINE BUTTON Btn_NetPrem 
     LABEL "Net Premium" 
     SIZE 18.6 BY 1.14
     FONT 1.

DEFINE BUTTON Btn_NetPrem-2 
     LABEL "% Net Premium" 
     SIZE 18.6 BY 1.14
     FONT 1.

DEFINE BUTTON Btn_Number 
     LABEL "Number" 
     SIZE 18.6 BY 1.14
     FONT 1.

DEFINE BUTTON Btn_Number-2 
     LABEL "% Number" 
     SIZE 18.6 BY 1.14
     FONT 1.

DEFINE BUTTON Btn_Period 
     LABEL "Period" 
     SIZE 18.6 BY 1.14
     FONT 1.

DEFINE BUTTON Btn_Product 
     LABEL "Product" 
     SIZE 18.6 BY 1.14
     FONT 1.

DEFINE BUTTON Btn_Production 
     LABEL "Production" 
     SIZE 18.6 BY 1.14
     FONT 1.

DEFINE VARIABLE FL-BY AS CHARACTER FORMAT "X(256)":U INITIAL "By :" 
      VIEW-AS TEXT 
     SIZE 5 BY .62
     FONT 4 NO-UNDO.

DEFINE VARIABLE FL-Net-Prem AS CHARACTER FORMAT "X(256)":U INITIAL " % Net Premium :" 
      VIEW-AS TEXT 
     SIZE 19.2 BY .62
     FONT 4 NO-UNDO.

DEFINE VARIABLE FL-Numb AS CHARACTER FORMAT "X(256)":U INITIAL " % Number :" 
      VIEW-AS TEXT 
     SIZE 15 BY .62
     FONT 4 NO-UNDO.

DEFINE VARIABLE FL-Sort AS CHARACTER FORMAT "X(256)":U INITIAL " Sort" 
      VIEW-AS TEXT 
     SIZE 5.6 BY .62
     FONT 4 NO-UNDO.

DEFINE VARIABLE FL-VAR AS CHARACTER FORMAT "X(256)":U INITIAL "Period" 
      VIEW-AS TEXT 
     SIZE 13 BY .62
     FONT 4 NO-UNDO.

DEFINE VARIABLE RdSet-Numb AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "% of Total", 1,
"% of Row", 2,
"% of Column", 3
     SIZE 16 BY 3.81
     FGCOLOR 1 FONT 1 NO-UNDO.

DEFINE VARIABLE RdSet-Percent AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "% of Total", 1,
"% of Row", 2,
"% of Column", 3
     SIZE 20 BY 3.81
     FGCOLOR 1 FONT 1 NO-UNDO.

DEFINE VARIABLE RdSet-Sort AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Asc.", 1,
"Desc.", 2,
"Net Premium", 3,
"Number", 4
     SIZE 22.2 BY 3.1
     FGCOLOR 9 FONT 1 NO-UNDO.

DEFINE RECTANGLE RECT-81
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 20 BY 5.24 TOOLTIP "Drag & Drop Button Under Rows or Columns".

DEFINE RECTANGLE RECT-82
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 20 BY 1.67.

DEFINE RECTANGLE RECT-84
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 20 BY 5.24 TOOLTIP "Drag & Drop Button Under Data".

DEFINE RECTANGLE RECT-Col
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 70 BY 2.86
     BGCOLOR 15 .

DEFINE RECTANGLE RECT-Data
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 47.8 BY 7.86
     BGCOLOR 7 .

DEFINE RECTANGLE RECT-Numb
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 27.6 BY 4.52.

DEFINE RECTANGLE RECT-Prem
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 27 BY 4.52.

DEFINE RECTANGLE RECT-Row
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 22.2 BY 7.86
     BGCOLOR 15 .

DEFINE RECTANGLE RECT-Sort
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 31 BY 3.86.

DEFINE RECTANGLE RECT-SUB
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 31 BY 1.24.

DEFINE VARIABLE TGL-SubTot AS LOGICAL INITIAL no 
     LABEL "Compute Subtotals" 
     VIEW-AS TOGGLE-BOX
     SIZE 23 BY .71
     FGCOLOR 4 FONT 4 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     Btn_Close AT ROW 1.43 COL 79.4
     Btn_Cancel AT ROW 1.43 COL 86
     Btn_Period AT ROW 3.19 COL 73
     Btn_Product AT ROW 4.38 COL 73
     Btn_Agent AT ROW 5.57 COL 73
     Btn_Production AT ROW 6.76 COL 73
     Btn_NetPrem AT ROW 8.62 COL 73
     Btn_Number AT ROW 9.81 COL 73
     Btn_NetPrem-2 AT ROW 11 COL 73
     Btn_Number-2 AT ROW 12.19 COL 73
     RdSet-Percent AT ROW 12.76 COL 4 NO-LABEL
     RdSet-Numb AT ROW 12.76 COL 31.2 NO-LABEL
     RdSet-Sort AT ROW 14.38 COL 63 NO-LABEL
     TGL-SubTot AT ROW 17.91 COL 63
     FL-Net-Prem AT ROW 12.05 COL 2 COLON-ALIGNED NO-LABEL
     FL-Numb AT ROW 12.05 COL 29.2 COLON-ALIGNED NO-LABEL
     FL-Sort AT ROW 13.67 COL 61 COLON-ALIGNED NO-LABEL
     FL-VAR AT ROW 13.67 COL 67.8 COLON-ALIGNED NO-LABEL
     FL-BY AT ROW 13.67 COL 80.8 COLON-ALIGNED NO-LABEL
     RECT-SUB AT ROW 17.67 COL 61.2
     RECT-Sort AT ROW 13.91 COL 61.2
     RECT-Numb AT ROW 12.29 COL 28.6
     RECT-Prem AT ROW 12.29 COL 2
     RECT-84 AT ROW 8.38 COL 72.4
     "D A T A" VIEW-AS TEXT
          SIZE 9 BY .71 AT ROW 4.33 COL 44
          BGCOLOR 7 FGCOLOR 15 
     "R O W S" VIEW-AS TEXT
          SIZE 9 BY .71 AT ROW 4.33 COL 8.2
          BGCOLOR 15 
     RECT-Data AT ROW 4.1 COL 24
     RECT-Row AT ROW 4.1 COL 1.8
     RECT-81 AT ROW 2.95 COL 72.4
     "C O L U M N S" VIEW-AS TEXT
          SIZE 17 BY .71 AT ROW 1.48 COL 29.8
          BGCOLOR 15 
     RECT-82 AT ROW 1.24 COL 72.4
     RECT-Col AT ROW 1.24 COL 1.8
     SPACE(21.59) SKIP(14.99)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Define Pivot Table...".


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

ASSIGN 
       Btn_Agent:SELECTABLE IN FRAME MAIN-FRAME       = TRUE
       Btn_Agent:MOVABLE IN FRAME MAIN-FRAME          = TRUE.

ASSIGN 
       Btn_NetPrem:MOVABLE IN FRAME MAIN-FRAME          = TRUE.

ASSIGN 
       Btn_NetPrem-2:MOVABLE IN FRAME MAIN-FRAME          = TRUE.

ASSIGN 
       Btn_Number:MOVABLE IN FRAME MAIN-FRAME          = TRUE.

ASSIGN 
       Btn_Number-2:MOVABLE IN FRAME MAIN-FRAME          = TRUE.

ASSIGN 
       Btn_Period:SELECTABLE IN FRAME MAIN-FRAME       = TRUE
       Btn_Period:MOVABLE IN FRAME MAIN-FRAME          = TRUE.

ASSIGN 
       Btn_Product:SELECTABLE IN FRAME MAIN-FRAME       = TRUE
       Btn_Product:MOVABLE IN FRAME MAIN-FRAME          = TRUE.

ASSIGN 
       Btn_Production:SELECTABLE IN FRAME MAIN-FRAME       = TRUE
       Btn_Production:MOVABLE IN FRAME MAIN-FRAME          = TRUE.

/* SETTINGS FOR FILL-IN FL-BY IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR FILL-IN FL-Net-Prem IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR FILL-IN FL-Numb IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR FILL-IN FL-Sort IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR FILL-IN FL-VAR IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR RADIO-SET RdSet-Numb IN FRAME MAIN-FRAME
   5                                                                    */
/* SETTINGS FOR RADIO-SET RdSet-Percent IN FRAME MAIN-FRAME
   4                                                                    */
/* SETTINGS FOR RECTANGLE RECT-81 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-82 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-84 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-Col IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-Data IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-Numb IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR RECTANGLE RECT-Prem IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR RECTANGLE RECT-Row IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-Sort IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR RECTANGLE RECT-SUB IN FRAME MAIN-FRAME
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

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON ENTRY OF FRAME MAIN-FRAME /* Define Pivot Table... */
DO:

   DEF VAR   J   AS  INT NO-UNDO.
      
   ASSIGN COLCount = 0
          ROWCount = 0
          DATACount = 0.
            
      
  ASSIGN Btn_Product:Label = pProduct
         Btn_Product:TOOLTIP= Btn_Product:Label
         Btn_Agent:Label = pAgent
         Btn_Agent:TOOLTIP= Btn_Agent:Label
         Btn_NetPrem:Label = pNetPrem
         Btn_NetPrem:TOOLTIP= Btn_NetPrem:Label
         Btn_NetPrem-2:Label = "% " + pNetPrem
         Btn_NetPrem-2:TOOLTIP= Btn_NetPrem-2:Label
         RdSet-Sort:Radio-Buttons = "Asc." + ",1," + "Desc." + ",2," + pNetPrem + ",3," + "Number" + ",4".
         
  ASSIGN Btn_Period:TOOLTIP = Btn_Period:Label
         Btn_Production:TOOLTIP = Btn_Production:Label
         Btn_Number:TOOLTIP = Btn_Number:Label
         Btn_Number-2:TOOLTIP = Btn_Number-2:Label.         
           
  ASSIGN FL-Net-Prem:HIDDEN = TRUE
         Rect-Prem:HIDDEN = TRUE
         RdSet-Percent:HIDDEN = TRUE 
         FL-Numb:HIDDEN = TRUE
         Rect-Numb:HIDDEN = TRUE
         RdSet-Numb:HIDDEN = TRUE
         FL-Net-Prem:SCREEN-VALUE = "% " + pNetPrem. 
         
  ASSIGN FL-Sort:HIDDEN = TRUE
         FL-VAR:HIDDEN = TRUE
         FL-By:HIDDEN = TRUE
         Rect-Sort:HIDDEN = TRUE
         RdSet-Sort:HIDDEN = TRUE
         RECT-SUB:HIDDEN = TRUE
         TGL-SubTot:HIDDEN = TRUE.
  
      
  RdSet-Sort:Disable(pNetPrem).
  RdSet-Sort:Disable("Number").
 
  
  IF IOSettings <> "" THEN DO:
  
    ASSIGN FL-Sort:HIDDEN = FALSE
           FL-VAR:HIDDEN = FALSE
           FL-By:HIDDEN = FALSE
           Rect-Sort:HIDDEN = FALSE
           RdSet-Sort:HIDDEN = FALSE
           RECT-SUB:HIDDEN = FALSE
           TGL-SubTot:HIDDEN = FALSE.

    ASSIGN  Col-Arr[1] = ENTRY(1,IOSettings)
            Col-Arr[2] = ENTRY(2,IOSettings)
            Col-Arr[3] = ENTRY(3,IOSettings)
            Col-Arr[4] = ENTRY(4,IOSettings)
            Row-Arr[1] = ENTRY(5,IOSettings)
            Row-Arr[2] = ENTRY(6,IOSettings)
            Row-Arr[3] = ENTRY(7,IOSettings)
            Row-Arr[4] = ENTRY(8,IOSettings)
            Data-Arr[1] = ENTRY(9,IOSettings)
            Data-Arr[2] = ENTRY(10,IOSettings)
            Data-Arr[3] = ENTRY(11,IOSettings)
            Data-Arr[4] = ENTRY(12,IOSettings)
            vPercent = INTEGER(ENTRY(13,IOSettings))
            vPercent2 =INTEGER(ENTRY(14,IOSettings)).
   
        CREATE SORTORDER.
        ASSIGN SORTORDER.Butt-Name = ENTRY(15,IOSettings)
               SORTORDER.Sort-Option = ENTRY(16,IOSettings)
               SORTORDER.Compute-Sub = ENTRY(17,IOSettings).
        
        CREATE SORTORDER.
        ASSIGN SORTORDER.Butt-Name = ENTRY(18,IOSettings)
               SORTORDER.Sort-Option = ENTRY(19,IOSettings)
               SORTORDER.Compute-Sub = ENTRY(20,IOSettings).        
        
        CREATE SORTORDER.
        ASSIGN SORTORDER.Butt-Name = ENTRY(21,IOSettings)
               SORTORDER.Sort-Option = ENTRY(22,IOSettings)
               SORTORDER.Compute-Sub = ENTRY(23,IOSettings).
        
        CREATE SORTORDER.
        ASSIGN SORTORDER.Butt-Name = ENTRY(24,IOSettings)
               SORTORDER.Sort-Option = ENTRY(25,IOSettings)
               SORTORDER.Compute-Sub = ENTRY(26,IOSettings).  
               
               
        RUN Reposition_Cols.  
        RUN Reposition_Rows.
        RUN Reposition_Data.
        
        DO J = 1 TO 4:
            IF Col-Arr[J] <> "" then ASSIGN COLCount = COLCount + 1.
            IF Row-Arr[J] <> "" then ASSIGN ROWCount = ROWCount + 1.
            IF Data-Arr[J] <> "" then DO:
                ASSIGN DATACount = DATACount + 1.
                IF Data-Arr[J] = "Btn_NetPrem-2" THEN DO:
                    ASSIGN FL-Net-Prem:HIDDEN = FALSE
                           Rect-Prem:HIDDEN = FALSE
                           RdSet-Percent:HIDDEN = FALSE
                           RdSet-Percent:SCREEN-VALUE = STRING(vPercent).
                    
                END.
                IF Data-Arr[J] = "Btn_Number-2" THEN DO:
                     ASSIGN FL-Numb:HIDDEN = FALSE
                            Rect-Numb:HIDDEN = FALSE
                            RdSet-Numb:HIDDEN = FALSE
                            RdSet-Numb:SCREEN-VALUE = STRING(vPercent2).
                END.
                IF Data-Arr[J] = "Btn_NetPrem" THEN DO:
                    RdSet-Sort:Enable(pNetPrem).
                END.
                IF Data-Arr[J] = "Btn_Number" THEN DO:
                    RdSet-Sort:Enable("Number").
                END.

            END.
             
        END.
        
  END.
          
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Define Pivot Table... */
DO:
      
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Agent
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Agent MAIN-FRAME
ON CHOOSE OF Btn_Agent IN FRAME MAIN-FRAME /* Agent */
DO:
  ASSIGN FL-VAR:SCREEN-VALUE = Btn_Agent:LABEL.
 END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Agent MAIN-FRAME
ON END-MOVE OF Btn_Agent IN FRAME MAIN-FRAME /* Agent */
DO:
RUN Get_EndPos ( Btn_Agent:Handle, OUTPUT EndPos).
RUN PROCESS_DROP ( Btn_Agent:Handle, Ini-RowAg, Ini-ColAg ).

IF EndPos = "ColsRect" OR EndPos = "RowsRect" THEN DO:
     ASSIGN FL-Sort:HIDDEN = FALSE
            FL-VAR:HIDDEN = FALSE
            FL-By:HIDDEN = FALSE
            Rect-Sort:HIDDEN = FALSE
            RdSet-Sort:HIDDEN = FALSE
            RECT-SUB:HIDDEN = FALSE
            TGL-SubTot:HIDDEN = FALSE.
            FL-VAR:SCREEN-VALUE = Btn_Agent:LABEL.
     
    IF NOT CAN-FIND(SORTORDER WHERE SORTORDER.Butt-Name = Btn_Agent:LABEL) THEN DO: 
        CREATE SORTORDER.
        ASSIGN SORTORDER.Butt-Name = Btn_Agent:LABEL
               SORTORDER.Sort-Option = "1".
        IF NOT(TGL-SubTot) THEN
                ASSIGN SORTORDER.Compute-Sub = "1".
        ELSE 
                ASSIGN SORTORDER.Compute-Sub = "2".

    END.

END.
IF Btn_Agent:row = Ini-RowAg And Btn_Agent:Col = Ini-ColAg THEN DO:
       FIND FIRST SORTORDER WHERE SORTORDER.Butt-Name = Btn_Agent:LABEL NO-ERROR.
       IF AVAILABLE SORTORDER THEN DO:
           ASSIGN SORTORDER.Sort-Option = "1".
           ASSIGN RdSet-Sort:SCREEN-VALUE = SORTORDER.Sort-Option.
           DELETE SORTORDER.
       END.
END.


END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Agent MAIN-FRAME
ON SELECTION OF Btn_Agent IN FRAME MAIN-FRAME /* Agent */
DO:
   ASSIGN FL-VAR:SCREEN-VALUE = Btn_Agent:LABEL.
   FIND FIRST SORTORDER WHERE SORTORDER.Butt-Name = Btn_Agent:Label NO-ERROR.
   IF AVAILABLE SORTORDER THEN DO:
       ASSIGN RdSet-Sort:SCREEN-VALUE = SORTORDER.Sort-Option.
       IF SORTORDER.Compute-Sub = "2" THEN
                ASSIGN TGL-SubTot:SCREEN-VALUE = "yes".
       ELSE 
                ASSIGN TGL-SubTot:SCREEN-VALUE = "NO".

   END. 
  IF Btn_Agent:Row = Ini-RowAg AND Btn_Agent:Col = Ini-ColAg THEN 
       ASSIGN RdSet-Sort:SCREEN-VALUE = "1".

 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Agent MAIN-FRAME
ON START-MOVE OF Btn_Agent IN FRAME MAIN-FRAME /* Agent */
DO:
 RUN Get_StartPos ( Btn_Agent:Handle, OUTPUT StartPos).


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


&Scoped-define SELF-NAME Btn_NetPrem
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_NetPrem MAIN-FRAME
ON END-MOVE OF Btn_NetPrem IN FRAME MAIN-FRAME /* Net Premium */
DO:
RUN Get_EndPos ( Btn_NetPrem:Handle, OUTPUT EndPos).
RUN PROCESS_DataDROP ( Btn_NetPrem:Handle, Ini-RowNet, Ini-ColNet ).

IF EndPos = "DataRect" THEN DO:
    RdSet-Sort:ENABLE(pNetPrem).
   
END.
IF Btn_NetPrem:row = Ini-RowNet And Btn_NetPrem:Col = Ini-ColNet THEN DO:
        
        RdSet-Sort:DISABLE(pNetPrem).
        FOR EACH SORTORDER NO-LOCK:
            IF SORTORDER.Sort-Option = "3" THEN DO:
                MESSAGE "Sort Order of ''" Butt-Name "'' has been set to ''Asc.''" VIEW-AS ALERT-BOX INFORMATION.
                ASSIGN SORTORDER.Sort-Option = "1".
                
            END.
        END.
   
END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_NetPrem MAIN-FRAME
ON START-MOVE OF Btn_NetPrem IN FRAME MAIN-FRAME /* Net Premium */
DO:
  RUN Get_StartPos ( Btn_NetPrem:Handle, OUTPUT StartPos).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_NetPrem-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_NetPrem-2 MAIN-FRAME
ON END-MOVE OF Btn_NetPrem-2 IN FRAME MAIN-FRAME /* % Net Premium */
DO:
RUN Get_EndPos ( Btn_NetPrem-2:Handle, OUTPUT EndPos).
RUN PROCESS_DataDROP ( Btn_NetPrem-2:Handle, Ini-RowNet2, Ini-ColNet2 ).

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_NetPrem-2 MAIN-FRAME
ON START-MOVE OF Btn_NetPrem-2 IN FRAME MAIN-FRAME /* % Net Premium */
DO:
  RUN Get_StartPos ( Btn_NetPrem-2:Handle, OUTPUT StartPos).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Number
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Number MAIN-FRAME
ON END-MOVE OF Btn_Number IN FRAME MAIN-FRAME /* Number */
DO:
RUN Get_EndPos ( Btn_Number:Handle, OUTPUT EndPos).
RUN PROCESS_DataDROP ( Btn_Number:Handle, Ini-RowNum, Ini-ColNum ).

IF EndPos = "DataRect" THEN 
    RdSet-Sort:ENABLE("Number").
IF Btn_Number:row = Ini-RowNum And Btn_Number:Col = Ini-ColNum THEN DO:
        RdSet-Sort:DISABLE("Number").
        FOR EACH SORTORDER NO-LOCK:
            IF SORTORDER.Sort-Option = "4" THEN DO:
                MESSAGE "Sort Order of ''" Butt-Name "'' has been set to ''Asc.''" VIEW-AS ALERT-BOX INFORMATION.
                ASSIGN SORTORDER.Sort-Option = "1".
            END.
        END.
end.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Number MAIN-FRAME
ON START-MOVE OF Btn_Number IN FRAME MAIN-FRAME /* Number */
DO:
  RUN Get_StartPos ( Btn_Number:Handle, OUTPUT StartPos).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Number-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Number-2 MAIN-FRAME
ON END-MOVE OF Btn_Number-2 IN FRAME MAIN-FRAME /* % Number */
DO:
RUN Get_EndPos ( Btn_Number-2:Handle, OUTPUT EndPos).
RUN PROCESS_DataDROP ( Btn_Number-2:Handle, Ini-RowNum2, Ini-ColNum2 ).

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Number-2 MAIN-FRAME
ON START-MOVE OF Btn_Number-2 IN FRAME MAIN-FRAME /* % Number */
DO:
  RUN Get_StartPos ( Btn_Number-2:Handle, OUTPUT StartPos).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Period
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Period MAIN-FRAME
ON CHOOSE OF Btn_Period IN FRAME MAIN-FRAME /* Period */
DO:
  ASSIGN FL-VAR:SCREEN-VALUE = Btn_Period:LABEL.
    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Period MAIN-FRAME
ON END-MOVE OF Btn_Period IN FRAME MAIN-FRAME /* Period */
DO:
RUN Get_EndPos ( Btn_Period:Handle, OUTPUT EndPos).
RUN PROCESS_DROP ( Btn_Period:Handle, Ini-RowPe, Ini-ColPe ).

IF EndPos = "ColsRect" OR EndPos = "RowsRect" THEN DO:
     ASSIGN FL-Sort:HIDDEN = FALSE
            FL-VAR:HIDDEN = FALSE
            FL-By:HIDDEN = FALSE
            Rect-Sort:HIDDEN = FALSE
            RdSet-Sort:HIDDEN = FALSE
            RECT-SUB:HIDDEN = FALSE
            TGL-SubTot:HIDDEN = FALSE.
            FL-VAR:SCREEN-VALUE = Btn_Period:LABEL.
    IF NOT CAN-FIND(SORTORDER WHERE SORTORDER.Butt-Name = Btn_Period:LABEL) THEN DO:       
        CREATE SORTORDER.
        ASSIGN SORTORDER.Butt-Name = Btn_Period:LABEL
               SORTORDER.Sort-Option = "1".
        IF NOT(TGL-SubTot) THEN
                ASSIGN SORTORDER.Compute-Sub = "1".
        ELSE 
                ASSIGN SORTORDER.Compute-Sub = "2".
         
    END.
         
END.
IF Btn_Period:row = Ini-RowPe And Btn_Period:Col = Ini-ColPe THEN DO:

       FIND FIRST SORTORDER WHERE SORTORDER.Butt-Name = Btn_Period:LABEL NO-ERROR.
       IF AVAILABLE SORTORDER THEN DO:
           ASSIGN SORTORDER.Sort-Option = "1".
           ASSIGN RdSet-Sort:SCREEN-VALUE = SORTORDER.Sort-Option.
           DELETE SORTORDER. 
       END.
    
END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Period MAIN-FRAME
ON SELECTION OF Btn_Period IN FRAME MAIN-FRAME /* Period */
DO:
  ASSIGN FL-VAR:SCREEN-VALUE = Btn_Period:LABEL.
  FIND FIRST SORTORDER WHERE SORTORDER.Butt-Name = Btn_Period:Label NO-ERROR.
  IF AVAILABLE SORTORDER THEN DO:
      ASSIGN RdSet-Sort:SCREEN-VALUE = SORTORDER.Sort-Option.
      IF SORTORDER.Compute-Sub = "2" THEN
                ASSIGN TGL-SubTot:SCREEN-VALUE = "yes".
      ELSE 
                ASSIGN TGL-SubTot:SCREEN-VALUE = "NO".
  END.

  
  
 IF Btn_Period:Row = Ini-RowPe AND Btn_Period:Col = Ini-ColPe THEN 
     ASSIGN RdSet-Sort:SCREEN-VALUE = "1".

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Period MAIN-FRAME
ON START-MOVE OF Btn_Period IN FRAME MAIN-FRAME /* Period */
DO:
    
    RUN Get_StartPos ( Btn_Period:Handle, OUTPUT StartPos).
 
 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Product
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Product MAIN-FRAME
ON CHOOSE OF Btn_Product IN FRAME MAIN-FRAME /* Product */
DO:
  ASSIGN FL-VAR:SCREEN-VALUE = Btn_Product:LABEL.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Product MAIN-FRAME
ON END-MOVE OF Btn_Product IN FRAME MAIN-FRAME /* Product */
DO:
RUN Get_EndPos ( Btn_Product:Handle, OUTPUT EndPos).
RUN PROCESS_DROP ( Btn_Product:Handle, Ini-RowPr, Ini-ColPr ).

IF EndPos = "ColsRect" OR EndPos = "RowsRect" THEN DO:
     ASSIGN FL-Sort:HIDDEN = FALSE
            FL-VAR:HIDDEN = FALSE
            FL-By:HIDDEN = FALSE
            Rect-Sort:HIDDEN = FALSE
            RdSet-Sort:HIDDEN = FALSE
            RECT-SUB:HIDDEN = FALSE
            TGL-SubTot:HIDDEN = FALSE.
            FL-VAR:SCREEN-VALUE = Btn_Product:LABEL.
     IF NOT CAN-FIND(SORTORDER WHERE SORTORDER.Butt-Name = Btn_PRODUCT:LABEL) THEN DO:
         CREATE SORTORDER.
         ASSIGN SORTORDER.Butt-Name = Btn_Product:LABEL
                SORTORDER.Sort-Option = "1".
         IF NOT(TGL-SubTot) THEN
                ASSIGN SORTORDER.Compute-Sub = "1".
         ELSE 
                ASSIGN SORTORDER.Compute-Sub = "2".

     END.

END.

IF Btn_Product:row = Ini-RowPr And Btn_Product:Col = Ini-ColPr THEN DO:
       FIND FIRST SORTORDER WHERE SORTORDER.Butt-Name = Btn_Product:LABEL NO-ERROR.
       IF AVAILABLE SORTORDER THEN DO:
           ASSIGN SORTORDER.Sort-Option = "1".
           ASSIGN RdSet-Sort:SCREEN-VALUE = SORTORDER.Sort-Option.
           DELETE SORTORDER.
       END.
END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Product MAIN-FRAME
ON SELECTION OF Btn_Product IN FRAME MAIN-FRAME /* Product */
DO:
  ASSIGN FL-VAR:SCREEN-VALUE = Btn_Product:LABEL.
  FIND FIRST SORTORDER WHERE SORTORDER.Butt-Name = Btn_Product:Label NO-ERROR.
  IF AVAILABLE SORTORDER THEN DO:
        ASSIGN RdSet-Sort:SCREEN-VALUE = SORTORDER.Sort-Option.
        IF SORTORDER.Compute-Sub = "2" THEN
                ASSIGN TGL-SubTot:SCREEN-VALUE = "yes".
      ELSE 
                ASSIGN TGL-SubTot:SCREEN-VALUE = "NO".

  END.        
  
  IF Btn_Product:Row = Ini-RowPr AND Btn_Product:Col = Ini-ColPr THEN
      ASSIGN RdSet-Sort:SCREEN-VALUE = "1".


END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Product MAIN-FRAME
ON START-MOVE OF Btn_Product IN FRAME MAIN-FRAME /* Product */
DO:
 RUN Get_StartPos ( Btn_Product:Handle, OUTPUT StartPos).


END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Production
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Production MAIN-FRAME
ON CHOOSE OF Btn_Production IN FRAME MAIN-FRAME /* Production */
DO:
  ASSIGN FL-VAR:SCREEN-VALUE = Btn_Production:LABEL.
 END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Production MAIN-FRAME
ON END-MOVE OF Btn_Production IN FRAME MAIN-FRAME /* Production */
DO:
RUN Get_EndPos ( Btn_Production:Handle, OUTPUT EndPos).
RUN PROCESS_DROP ( Btn_Production:Handle, Ini-RowPRD, Ini-ColPRD ).

IF EndPos = "ColsRect" OR EndPos = "RowsRect" THEN DO:
     ASSIGN FL-Sort:HIDDEN = FALSE
            FL-VAR:HIDDEN = FALSE
            FL-By:HIDDEN = FALSE
            Rect-Sort:HIDDEN = FALSE
            RdSet-Sort:HIDDEN = FALSE
            RECT-SUB:HIDDEN = FALSE
            TGL-SubTot:HIDDEN = FALSE.
            FL-VAR:SCREEN-VALUE = Btn_Production:LABEL.
            
     IF NOT CAN-FIND(SORTORDER WHERE SORTORDER.Butt-Name = Btn_Production:LABEL) THEN DO: 
         CREATE SORTORDER.
         ASSIGN SORTORDER.Butt-Name = Btn_Production:LABEL
                SORTORDER.Sort-Option = "1".
         IF NOT(TGL-SubTot) THEN
                ASSIGN SORTORDER.Compute-Sub = "1".
         ELSE 
                ASSIGN SORTORDER.Compute-Sub = "2".

     END.
 

END.
IF Btn_Production:row = Ini-RowPRD And Btn_Production:Col = Ini-ColPRD THEN DO:
       FIND FIRST SORTORDER WHERE SORTORDER.Butt-Name = Btn_Production:LABEL NO-ERROR.
       IF AVAILABLE SORTORDER THEN DO:
           ASSIGN SORTORDER.Sort-Option = "1".
           ASSIGN RdSet-Sort:SCREEN-VALUE = SORTORDER.Sort-Option.
           DELETE SORTORDER.
       END.
END.



END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Production MAIN-FRAME
ON SELECTION OF Btn_Production IN FRAME MAIN-FRAME /* Production */
DO:
    ASSIGN FL-VAR:SCREEN-VALUE = Btn_Production:LABEL.
    FIND FIRST SORTORDER WHERE SORTORDER.Butt-Name = Btn_Production:Label NO-ERROR.
    IF AVAILABLE SORTORDER THEN DO:
        ASSIGN RdSet-Sort:SCREEN-VALUE = SORTORDER.Sort-Option.
        IF SORTORDER.Compute-Sub = "2" THEN
                ASSIGN TGL-SubTot:SCREEN-VALUE = "yes".
      ELSE 
                ASSIGN TGL-SubTot:SCREEN-VALUE = "NO".

    END.
    IF Btn_Production:Row = Ini-RowPrd AND Btn_Production:Col = Ini-ColPrd THEN 
              ASSIGN RdSet-Sort:SCREEN-VALUE = "1".


END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Production MAIN-FRAME
ON START-MOVE OF Btn_Production IN FRAME MAIN-FRAME /* Production */
DO:
 RUN Get_StartPos ( Btn_Production:Handle, OUTPUT StartPos).


END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RdSet-Sort
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RdSet-Sort MAIN-FRAME
ON VALUE-CHANGED OF RdSet-Sort IN FRAME MAIN-FRAME
DO:
   
    ASSIGN FL-VAR.
    FIND FIRST SORTORDER WHERE SORTORDER.Butt-Name = FL-VAR NO-ERROR.
    IF AVAILABLE SORTORDER THEN
        ASSIGN SORTORDER.Sort-Option = RdSet-Sort:screen-value.
 
 
 IF Btn_Period:Row = Ini-RowPe AND Btn_Period:Col = Ini-ColPe AND FL-VAR = "Period" 
        AND Btn_Period:Selected THEN DO:
              ASSIGN RdSet-Sort:SCREEN-VALUE = "1".
 END.
 IF Btn_Product:Row = Ini-RowPr AND Btn_Product:Col = Ini-ColPr AND FL-VAR = "Product" 
        AND Btn_Product:Selected THEN DO:
              ASSIGN RdSet-Sort:SCREEN-VALUE = "1".
 END.
 IF Btn_Agent:Row = Ini-RowAg AND Btn_Agent:Col = Ini-ColAg AND FL-VAR = "Agent" 
        AND Btn_Agent:Selected THEN DO:
              ASSIGN RdSet-Sort:SCREEN-VALUE = "1".
 END.
 IF Btn_Production:Row = Ini-RowPrd AND Btn_Production:Col = Ini-ColPrd AND FL-VAR = "Production" 
        AND Btn_Production:Selected THEN DO:
              ASSIGN RdSet-Sort:SCREEN-VALUE = "1".
 END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME TGL-SubTot
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TGL-SubTot MAIN-FRAME
ON VALUE-CHANGED OF TGL-SubTot IN FRAME MAIN-FRAME /* Compute Subtotals */
DO:
    ASSIGN FL-VAR
           TGL-SubTot.
    FIND FIRST SORTORDER WHERE SORTORDER.Butt-Name = FL-VAR NO-ERROR.
    IF AVAILABLE SORTORDER THEN
        IF NOT(TGL-SubTot) THEN
                ASSIGN SORTORDER.Compute-Sub = "1".
        ELSE 
                ASSIGN SORTORDER.Compute-Sub = "2".

   
 
 IF Btn_Period:Row = Ini-RowPe AND Btn_Period:Col = Ini-ColPe AND FL-VAR = "Period" 
        AND Btn_Period:Selected THEN DO:
              ASSIGN RdSet-Sort:SCREEN-VALUE = "1"
                     TGL-SubTot:SCREEN-VALUE = "NO".
 END.
 IF Btn_Product:Row = Ini-RowPr AND Btn_Product:Col = Ini-ColPr AND FL-VAR = "Product" 
        AND Btn_Product:Selected THEN DO:
              ASSIGN RdSet-Sort:SCREEN-VALUE = "1"
                     TGL-SubTot:SCREEN-VALUE = "NO".
 END.
 IF Btn_Agent:Row = Ini-RowAg AND Btn_Agent:Col = Ini-ColAg AND FL-VAR = "Agent" 
        AND Btn_Agent:Selected THEN DO:
              ASSIGN RdSet-Sort:SCREEN-VALUE = "1"
                     TGL-SubTot:SCREEN-VALUE = "NO".
 END.
 IF Btn_Production:Row = Ini-RowPrd AND Btn_Production:Col = Ini-ColPrd AND FL-VAR = "Production" 
        AND Btn_Production:Selected THEN DO:
              ASSIGN RdSet-Sort:SCREEN-VALUE = "1"
                     TGL-SubTot:SCREEN-VALUE = "NO".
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
   RUN enable_UI.
   
   ASSIGN Ini-RowPe  = Btn_Period:row
          Ini-ColPe  = Btn_Period:Col
          Ini-RowPR  = Btn_Product:row
          Ini-ColPR  = Btn_Product:Col
          Ini-RowAG  = Btn_Agent:row
          Ini-ColAG  = Btn_Agent:Col
          Ini-RowPRD = Btn_Production:row
          Ini-ColPRD = Btn_Production:Col
          Ini-RowNet = Btn_NetPrem:row
          Ini-ColNet = Btn_NetPrem:Col
          Ini-RowNum = Btn_Number:row
          Ini-ColNum = Btn_Number:Col
          Ini-RowNet2 = Btn_NetPrem-2:row
          Ini-ColNet2 = Btn_NetPrem-2:Col
          Ini-RowNum2 = Btn_Number-2:row
          Ini-ColNum2 = Btn_Number-2:Col.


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


  ASSIGN COLCount = 0
          ROWCount = 0
          DATACount = 0.      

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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Compress_CoL MAIN-FRAME 
PROCEDURE Compress_CoL :
/*------------------------------------------------------------------------------
  Purpose:  Compresses the Columns Array. i.e.: it shifts the data inside the
            Array, eliminating the empty elements.   
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR TEMP-ARR    AS  CHAR    NO-UNDO EXTENT  4.
DEF VAR I           AS  INT     NO-UNDO.
DEF VAR J           AS  INT     NO-UNDO.

ASSIGN J = 0.

DO I = 1 TO 4:
    IF Col-Arr[i] <> "" THEN
        ASSIGN  J = J + 1
                TEMP-ARR[J] = Col-Arr[i]
                Col-Arr[I] = "".
                
END.

DO I = 1 TO J:
    ASSIGN  Col-Arr[i] = TEMP-ARR[I].
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Compress_Data MAIN-FRAME 
PROCEDURE Compress_Data :
/*------------------------------------------------------------------------------
  Purpose: Compresses the Data Array. i.e.: it shifts the data inside the
            Array, eliminating the empty elements.   
     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR TEMP-ARR    AS  CHAR    NO-UNDO EXTENT  4.
DEF VAR I           AS  INT     NO-UNDO.
DEF VAR J           AS  INT     NO-UNDO.

ASSIGN J = 0.

DO I = 1 TO 4:
    IF Data-Arr[i] <> "" THEN
        ASSIGN  J = J + 1
                TEMP-ARR[J] = Data-Arr[i]
                Data-Arr[I] = "".
                
END.

DO I = 1 TO J:
    ASSIGN  Data-Arr[i] = TEMP-ARR[I].
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Compress_Row MAIN-FRAME 
PROCEDURE Compress_Row :
/*------------------------------------------------------------------------------
  Purpose:  Compresses the Rows Array. i.e.: it shifts the data inside the
            Array, eliminating the empty elements.   
   
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR TEMP-ARR    AS  CHAR    NO-UNDO EXTENT  4.
DEF VAR I           AS  INT     NO-UNDO.
DEF VAR J           AS  INT     NO-UNDO.

ASSIGN J = 0.

DO I = 1 TO 4:
    IF Row-Arr[i] <> "" THEN
        ASSIGN  J = J + 1
                TEMP-ARR[J] = Row-Arr[i]
                Row-Arr[I] = "".
                
END.

DO I = 1 TO J:
    ASSIGN  Row-Arr[i] = TEMP-ARR[I].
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
  DISPLAY RdSet-Percent RdSet-Numb RdSet-Sort TGL-SubTot FL-Net-Prem FL-Numb 
          FL-Sort FL-VAR FL-BY 
      WITH FRAME MAIN-FRAME.
  ENABLE Btn_Close Btn_Cancel Btn_Period Btn_Product Btn_Agent Btn_Production 
         Btn_NetPrem Btn_Number Btn_NetPrem-2 Btn_Number-2 RdSet-Percent 
         RdSet-Numb RdSet-Sort TGL-SubTot 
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


DO WITH FRAME MAIN-FRAME:

IF Data-Arr[1] <> "Btn_NetPrem" AND Data-Arr[2] <> "Btn_NetPrem" 
    AND Data-Arr[3] <> "Btn_NetPrem" AND Data-Arr[4] <> "Btn_NetPrem" 
    AND Data-Arr[1] <> "Btn_Number" AND Data-Arr[2] <> "Btn_Number" 
    AND Data-Arr[3] <> "Btn_Number" AND Data-Arr[4] <> "Btn_Number" THEN DO:
    
    MESSAGE "You must enter 'Premium' or 'Number' In the Data Area" VIEW-AS ALERT-BOX ERROR.
    ASSIGN vClose = FALSE.
END.
ELSE DO:
    ASSIGN vClose = true.
    
    
    ASSIGN FName = "PivTbl.txt"
           RdSet-Percent
           RdSet-Numb
           LC_FileName = GC_Dir + "PivTbl.txt"
           VPercent = RdSet-Percent
           vPercent2 = RdSet-Numb.
    
     ASSIGN IOSettings = Col-Arr[1] + "," + Col-Arr[2] + "," + Col-Arr[3] + "," + Col-Arr[4] + ","
                            + Row-Arr[1] + "," + Row-Arr[2] + "," + Row-Arr[3] + "," + Row-Arr[4] + ","
                            + Data-Arr[1] + "," + Data-Arr[2] + "," + Data-Arr[3] + "," + Data-Arr[4] + ","
                            + string(vPercent) + "," + string(vPercent2) + ",".
                            
    FOR EACH SORTORDER NO-LOCK:
         ASSIGN IOSettings = IOSettings + Butt-Name + "," + Sort-Option + "," + Compute-Sub + ",".
    END.


    
    DO I = 1 TO 4:
        CASE Col-Arr[I]:
            WHEN "Btn_Period" then ASSIGN Col-Arr[I] = Btn_Period:LABEL.
            WHEN "Btn_Product" then ASSIGN Col-Arr[I] = Btn_Product:LABEL.
            WHEN "Btn_Agent" then ASSIGN Col-Arr[I] = Btn_Agent:LABEL.
            WHEN "Btn_Production" then ASSIGN Col-Arr[I] = Btn_Production:LABEL.
        END CASE.
        CASE Row-Arr[I]:
            WHEN "Btn_Period" then ASSIGN Row-Arr[I] = Btn_Period:LABEL.
            WHEN "Btn_Product" then ASSIGN Row-Arr[I] = Btn_Product:LABEL.
            WHEN "Btn_Agent" then ASSIGN Row-Arr[I] = Btn_Agent:LABEL.
            WHEN "Btn_Production" then ASSIGN Row-Arr[I] = Btn_Production:LABEL.
        END CASE.
    END.
    DO I = 1 TO 4:
        CASE Data-Arr[I]:
            WHEN "Btn_NetPrem" then ASSIGN Data-Arr[I] = Btn_NetPrem:LABEL.
            WHEN "Btn_Number" then ASSIGN Data-Arr[I] = Btn_Number:LABEL.
            WHEN "Btn_NetPrem-2" then ASSIGN Data-Arr[I] = Btn_NetPrem-2:LABEL.
            WHEN "Btn_Number-2" then ASSIGN Data-Arr[I] = Btn_Number-2:LABEL.
        END CASE.
    END.
    
       OUTPUT STREAM R-STREAM TO VALUE(LC_FileName).
                                         
    EXPORT STREAM R-STREAM DELIMITER "," Col-Arr[1] Col-Arr[2] Col-Arr[3] Col-Arr[4].
    EXPORT STREAM R-STREAM DELIMITER "," Row-Arr[1] Row-Arr[2] Row-Arr[3] Row-Arr[4].
    EXPORT STREAM R-STREAM DELIMITER "," Data-Arr[1] Data-Arr[2] Data-Arr[3] Data-Arr[4].
    EXPORT STREAM R-STREAM DELIMITER "," vPercent vPercent2.
    FOR EACH SORTORDER NO-LOCK:
        EXPORT STREAM R-STREAM DELIMITER "," Butt-Name Sort-Option Compute-Sub.
    END.
    
    OUTPUT STREAM R-STREAM CLOSE.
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Process_DataDrop MAIN-FRAME 
PROCEDURE Process_DataDrop :
/*------------------------------------------------------------------------------
  Purpose:  Process the drop inside the data rectangle   
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DEF INPUT PARAMETER Btn_Name    AS  HANDLE  NO-UNDO.
DEF INPUT PARAMETER IniRow      AS  DEC     NO-UNDO.
DEF INPUT PARAMETER IniCoL      AS  DEC     NO-UNDO.

DEF VAR I   AS  INT     NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    IF StartPos = "OutSide" AND EndPos = "DataRect" THEN DO:
        ASSIGN  DataCount = DataCount + 1
                Data-Arr[DataCount] = Btn_Name:Name.
        Run Compress_Data.
        Run Reposition_Data.
    END.
     ELSE IF StartPos = "DataRect" AND (EndPos = "Outside" 
                  OR EndPos = "ColsRect" OR EndPos = "RowsRect" OR EndPos = "DataRect") THEN DO:
               ASSIGN   Btn_Name:Row = IniRow
                        Btn_Name:Col = IniCoL
                        DataCount = DataCount - 1.
               IF  Btn_Name:Name = "Btn_NetPrem-2" THEN DO:
                     ASSIGN FL-Net-Prem:HIDDEN = TRUE
                             Rect-Prem:HIDDEN = TRUE
                             RdSet-Percent:HIDDEN = TRUE.
               END.
               IF Btn_Name:Name = "Btn_Number-2" THEN DO:
                      ASSIGN FL-Numb:HIDDEN = TRUE
                             Rect-Numb:HIDDEN = TRUE
                             RdSet-Numb:HIDDEN = TRUE.
               END.

               Do I = 1 to 4:
                    IF Data-Arr[i] = Btn_Name:Name then
                            ASSIGN Data-Arr[i] = "".
               END.
               Run Compress_Data.
               Run Reposition_Data.
          END. 
          ELSE IF StartPos = "Outside" AND (EndPos = "Outside" 
                  OR EndPos = "ColsRect" OR EndPos = "RowsRect") THEN DO:
                  ASSIGN   Btn_Name:Row = IniRow
                           Btn_Name:Col = IniCoL.
                  
               END.




    DO I = 1 TO 4:
       IF Data-Arr[i] = "Btn_NetPrem-2" THEN DO:
            ASSIGN FL-Net-Prem:HIDDEN = FALSE
                   Rect-Prem:HIDDEN = FALSE
                   RdSet-Percent:HIDDEN = FALSE.
        END.
      
        IF Data-Arr[i] = "Btn_Number-2" THEN DO:
            ASSIGN FL-Numb:HIDDEN = FALSE
                   Rect-Numb:HIDDEN = FALSE
                   RdSet-Numb:HIDDEN = FALSE.
        END.
      
    END.
    
  
       
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Process_Drop MAIN-FRAME 
PROCEDURE Process_Drop :
/*------------------------------------------------------------------------------
  Purpose:   Process the drop inside the columns or the rows rectangle.  
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DEF INPUT PARAMETER Btn_Name    AS  HANDLE  NO-UNDO.
DEF INPUT PARAMETER IniRow      AS  DEC     NO-UNDO.
DEF INPUT PARAMETER IniCoL      AS  DEC     NO-UNDO.

DEF VAR I   AS  INT     NO-UNDO.


DO WITH FRAME MAIN-FRAME:
    IF StartPos = "OutSide" AND EndPos = "ColsRect" THEN DO:
        Assign  ColCount = ColCount + 1
                Col-Arr[ColCount] = Btn_Name:Name.
        RUN Compress_Col.
        RUN REPOSITION_COLS.        
     END.
     ELSE 
        IF StartPos = "ColsRect" AND (EndPos = "Outside" OR EndPos = "DataRect" OR EndPos = "ColsRect") THEN DO:
             ASSIGN Btn_Name:Row = IniRow
                    Btn_Name:Col = IniCoL
                    ColCount = ColCount - 1.
             do i = 1 to 4:
                IF Col-Arr[i] = Btn_Name:Name then
                    ASSIGN Col-Arr[i] = "".
             end.
             Run Compress_Col.
             Run Reposition_Cols.
                    
        END.
        ELSE 
            IF StartPos = "OutSide" AND EndPos = "RowsRect" THEN DO:
                ASSIGN  RowCount = RowCount + 1
                        Row-Arr[RowCount] = Btn_Name:Name.
                Run Compress_Row.
                Run Reposition_Rows.
            END.
            ELSE IF StartPos = "RowsRect" AND (EndPos = "Outside" OR EndPos = "DataRect" OR EndPos = "RowsRect")THEN DO:
                        ASSIGN Btn_Name:Row = IniRow
                               Btn_Name:Col = IniCoL
                               RowCount = RowCount - 1.
                        do i = 1 to 4:
                             IF Row-Arr[i] = Btn_Name:Name then
                                  ASSIGN Row-Arr[i] = "".
                        end.
                        Run Compress_Row.
                        Run Reposition_Rows.
                END.
                ELSE IF StartPos = "ColsRect" AND EndPos = "RowsRect" THEN DO:
                        ASSIGN  RowCount = RowCount + 1
                                Row-Arr[RowCount] = Btn_Name:Name
                                ColCount = ColCount - 1.
                        do i = 1 to 4:
                             IF Col-Arr[i] = Btn_Name:Name then
                                   ASSIGN Col-Arr[i] = "".
                        end.
                        Run Compress_Row.
                        Run Reposition_Rows.
                        Run Compress_Col.
                        Run Reposition_Cols.
                     END.
                ELSE IF StartPos = "RowsRect" AND EndPos = "ColsRect" THEN DO:
                        ASSIGN  ColCount = ColCount + 1
                                Col-Arr[ColCount] = Btn_Name:Name
                                RowCount = RowCount - 1.
                        do i = 1 to 4:
                            IF Row-Arr[i] = Btn_Name:Name then
                                 ASSIGN Row-Arr[i] = "".
                        end.
                        Run Compress_Row.
                        Run Reposition_Rows.
                        Run Compress_Col.
                        Run Reposition_Cols.
                    END.
                    ELSE IF StartPos = "OutSide" AND ( EndPos = "OutSide" OR EndPos = "DataRect" )THEN DO:
                            ASSIGN  Btn_Name:Row = IniRow
                                    Btn_Name:Col = IniCoL.

                         END.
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
------------------------------------------------------------------------------*/
DEF VAR  Btn_Name   AS   HANDLE  NO-UNDO.
DEF VAR  I          AS   INT     NO-UNDO. 



DO WITH FRAME MAIN-FRAME:
    DO I = 1 TO 4:
        
        CASE I:
            WHEN 1 THEN DO:
                CASE Col-Arr[1]:
                    WHEN "Btn_Period" then ASSIGN Btn_Name = Btn_Period:Handle.
                    WHEN "Btn_Product" then ASSIGN Btn_Name = Btn_Product:Handle.
                    WHEN "Btn_Agent" then ASSIGN Btn_Name = Btn_Agent:Handle.
                    WHEN "Btn_Production" then ASSIGN Btn_Name = Btn_Production:Handle.
                END CASE.
                IF Col-Arr[1] <> "" THEN
                    ASSIGN Btn_Name:Col = RectCCol1 + 1    
                           Btn_Name:ROW = (RECT-Col:Height / 2) - (Btn_Name:Height / 2) + RECT-Col:row + 0.2.
            END.
            WHEN 2 THEN DO:
                CASE Col-Arr[2]:
                    WHEN "Btn_Period" then ASSIGN Btn_Name = Btn_Period:Handle.
                    WHEN "Btn_Product" then ASSIGN Btn_Name = Btn_Product:Handle.
                    WHEN "Btn_Agent" then ASSIGN Btn_Name = Btn_Agent:Handle.
                    WHEN "Btn_Production" then ASSIGN Btn_Name = Btn_Production:Handle.
                END CASE.
                IF Col-Arr[2] <> "" THEN
                    ASSIGN Btn_Name:Col = RectCCol1 + (Btn_Name:Width) + 2
                           Btn_Name:ROW = (RECT-Col:Height / 2) - (Btn_Name:Height / 2) + RECT-Col:row + 0.2.
            END.
            WHEN 3 THEN DO:
                CASE Col-Arr[3]:
                    WHEN "Btn_Period" then ASSIGN Btn_Name = Btn_Period:Handle.
                    WHEN "Btn_Product" then ASSIGN Btn_Name = Btn_Product:Handle.
                    WHEN "Btn_Agent" then ASSIGN Btn_Name = Btn_Agent:Handle.
                    WHEN "Btn_Production" then ASSIGN Btn_Name = Btn_Production:Handle.
                END CASE.
                IF Col-Arr[3] <> "" THEN
                    ASSIGN Btn_Name:Col = RectCCol1 + (2 * Btn_Name:Width) + 3
                           Btn_Name:ROW = (RECT-Col:Height / 2) - (Btn_Name:Height / 2) + RECT-Col:row + 0.2.
            END.
            WHEN 4 THEN DO:
                CASE Col-Arr[4]:
                    WHEN "Btn_Period" then ASSIGN Btn_Name = Btn_Period:Handle.
                    WHEN "Btn_Product" then ASSIGN Btn_Name = Btn_Product:Handle.
                    WHEN "Btn_Agent" then ASSIGN Btn_Name = Btn_Agent:Handle.
                    WHEN "Btn_Production" then ASSIGN Btn_Name = Btn_Production:Handle.
                END CASE.
                IF Col-Arr[4] <> "" THEN
                    ASSIGN Btn_Name:Col = RectCCol1 + (3 * Btn_Name:Width) + 4
                           Btn_Name:ROW = (RECT-Col:Height / 2) - (Btn_Name:Height / 2) + RECT-Col:row + 0.2.
            END.
        END CASE.
    END.
END.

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
DEF VAR  Btn_Name   AS   HANDLE  NO-UNDO.
DEF VAR  I          AS   INT     NO-UNDO. 



DO WITH FRAME MAIN-FRAME:
    DO I = 1 TO 4:
        
        CASE I:
            WHEN 1 THEN DO:
                CASE Data-Arr[1]:
                    WHEN "Btn_NetPrem" then ASSIGN Btn_Name = Btn_NetPrem:Handle.
                    WHEN "Btn_Number" then ASSIGN Btn_Name = Btn_Number:Handle.
                    WHEN "Btn_NetPrem-2" then ASSIGN Btn_Name = Btn_NetPrem-2:Handle.
                    WHEN "Btn_Number-2" then ASSIGN Btn_Name = Btn_Number-2:Handle.
                END CASE.
                IF Data-Arr[1] <> "" THEN
                    ASSIGN  Btn_Name:Col = RectDCol1 + (RECT-DATA:WIDTH - Btn_Name:Width) / 2
                            Btn_Name:ROW = RectDRow1 + 1.

            END.
            WHEN 2 THEN DO:
                CASE Data-Arr[2]:
                    WHEN "Btn_NetPrem" then ASSIGN Btn_Name = Btn_NetPrem:Handle.
                    WHEN "Btn_Number" then ASSIGN Btn_Name = Btn_Number:Handle.
                    WHEN "Btn_NetPrem-2" then ASSIGN Btn_Name = Btn_NetPrem-2:Handle.
                    WHEN "Btn_Number-2" then ASSIGN Btn_Name = Btn_Number-2:Handle.
                END CASE.
                IF Data-Arr[2] <> "" THEN
                    ASSIGN Btn_Name:Col = RectDCol1 + (RECT-DATA:WIDTH - Btn_Name:Width) / 2
                         Btn_Name:ROW = RectDRow1 + Btn_Name:Height + 1.1. 

            END.
             WHEN 3 THEN DO:
                CASE Data-Arr[3]:
                    WHEN "Btn_NetPrem" then ASSIGN Btn_Name = Btn_NetPrem:Handle.
                    WHEN "Btn_Number" then ASSIGN Btn_Name = Btn_Number:Handle.
                    WHEN "Btn_NetPrem-2" then ASSIGN Btn_Name = Btn_NetPrem-2:Handle.
                    WHEN "Btn_Number-2" then ASSIGN Btn_Name = Btn_Number-2:Handle.
                END CASE.
                IF Data-Arr[3] <> "" THEN
                    ASSIGN  Btn_Name:Col = RectDCol1 + (RECT-DATA:WIDTH - Btn_Name:Width) / 2
                            Btn_Name:ROW = RectDRow1 + 2 * Btn_Name:Height + 1.2. 

             END.
            WHEN 4 THEN DO:
                CASE Data-Arr[4]:
                    WHEN "Btn_NetPrem" then ASSIGN Btn_Name = Btn_NetPrem:Handle.
                    WHEN "Btn_Number" then ASSIGN Btn_Name = Btn_Number:Handle.
                    WHEN "Btn_NetPrem-2" then ASSIGN Btn_Name = Btn_NetPrem-2:Handle.
                    WHEN "Btn_Number-2" then ASSIGN Btn_Name = Btn_Number-2:Handle.
                END CASE.
                IF Data-Arr[4] <> "" THEN
                    ASSIGN  Btn_Name:Col = RectDCol1 + (RECT-DATA:WIDTH - Btn_Name:Width) / 2
                            Btn_Name:ROW = RectDRow1 + 3 * Btn_Name:Height + 1.3. 

             END.

         END CASE.
    END.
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
------------------------------------------------------------------------------*/
DEF VAR  Btn_Name   AS   HANDLE  NO-UNDO.
DEF VAR  I          AS   INT     NO-UNDO. 



DO WITH FRAME MAIN-FRAME:
    DO I = 1 TO 4:
        
        CASE I:
            WHEN 1 THEN DO:
                CASE Row-Arr[1]:
                    WHEN "Btn_Period" then ASSIGN Btn_Name = Btn_Period:Handle.
                    WHEN "Btn_Product" then ASSIGN Btn_Name = Btn_Product:Handle.
                    WHEN "Btn_Agent" then ASSIGN Btn_Name = Btn_Agent:Handle.
                    WHEN "Btn_Production" then ASSIGN Btn_Name = Btn_Production:Handle.
                END CASE.
                IF Row-Arr[1] <> "" THEN
                    ASSIGN Btn_Name:Col = RectRCol1 + 1.6
                           Btn_Name:ROW = RectRRow1 + 1.1.
            END.
            WHEN 2 THEN DO:
                CASE Row-Arr[2]:
                    WHEN "Btn_Period" then ASSIGN Btn_Name = Btn_Period:Handle.
                    WHEN "Btn_Product" then ASSIGN Btn_Name = Btn_Product:Handle.
                    WHEN "Btn_Agent" then ASSIGN Btn_Name = Btn_Agent:Handle.
                    WHEN "Btn_Production" then ASSIGN Btn_Name = Btn_Production:Handle.
                END CASE.
                IF Row-Arr[2] <> "" THEN
                    ASSIGN Btn_Name:Col = RectRCol1 + 1.6
                           Btn_Name:ROW = Btn_Name:Height + RectRRow1 + 1.2.
            END.
            WHEN 3 THEN DO:
                CASE Row-Arr[3]:
                    WHEN "Btn_Period" then ASSIGN Btn_Name = Btn_Period:Handle.
                    WHEN "Btn_Product" then ASSIGN Btn_Name = Btn_Product:Handle.
                    WHEN "Btn_Agent" then ASSIGN Btn_Name = Btn_Agent:Handle.
                    WHEN "Btn_Production" then ASSIGN Btn_Name = Btn_Production:Handle.
                END CASE.
                IF Row-Arr[3] <> "" THEN
                     ASSIGN Btn_Name:Col = RectRCol1 + 1.6
                           Btn_Name:ROW = (2 * Btn_Name:Height) + RectRRow1 + 1.3.
            END.
            WHEN 4 THEN DO:
                CASE Row-Arr[4]:
                    WHEN "Btn_Period" then ASSIGN Btn_Name = Btn_Period:Handle.
                    WHEN "Btn_Product" then ASSIGN Btn_Name = Btn_Product:Handle.
                    WHEN "Btn_Agent" then ASSIGN Btn_Name = Btn_Agent:Handle.
                    WHEN "Btn_Production" then ASSIGN Btn_Name = Btn_Production:Handle.
                END CASE.
                IF Row-Arr[4] <> "" THEN
                    ASSIGN Btn_Name:Col = RectRCol1 + 1.6
                           Btn_Name:ROW = (3 * Btn_Name:Height) + RectRRow1 + 1.4.
            END.
        END CASE.
    END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


