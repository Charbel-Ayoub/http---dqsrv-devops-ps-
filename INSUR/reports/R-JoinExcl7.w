&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE ALL-TEMP NO-UNDO LIKE ims.PRDREP.
DEFINE SHARED TEMP-TABLE EXCL-TEMP NO-UNDO LIKE ims.PRDREP.
DEFINE SHARED TEMP-TABLE JOIN-TEMP NO-UNDO LIKE ims.PRDREP.
DEFINE TEMP-TABLE SELECTED-TEMP NO-UNDO LIKE ims.PRDREP.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\reports\R-JoinExcl4.w
  Description: Joins For Production Reports
      Author : Wassim EL-DEEK.
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\GetProg.i}

/* ***************************  Definitions  ************************** */
/*&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRun.i}
&ENDIF*/

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT PARAMETER PrdType    AS      CHAR NO-UNDO.
&ELSE
{incl\UIBisRUN.i}
DEF VAR PrdType     AS  CHAR    NO-UNDO.
ASSIGN PrdType = "PR".
&ENDIF 


/* Local Variable Definitions ---                                       */
DEF VAR LC_Work             AS CHAR NO-UNDO.
DEF VAR PCOUNT              AS INT  NO-UNDO.

DEF STREAM R-STREAM.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES PRDREP JOIN-TEMP EXCL-TEMP

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW PRDREP.Code1 PRDREP.Description 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH PRDREP ~
      WHERE PRDREP.Type = PrdType ~
 AND PRDREP.Code1 = Code2 ~
 AND PRDREP.Code2 <> "XXX" ~
 AND PRDREP.Code2 <> "" ~
 AND PRDREP.Station_No = Integer(GC_Station) NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW PRDREP
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW PRDREP


/* Definitions for BROWSE SEL-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-SEL-BRW JOIN-TEMP.Code1 ~
JOIN-TEMP.Description 
&Scoped-define ENABLED-FIELDS-IN-QUERY-SEL-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-SEL-BRW
&Scoped-define OPEN-QUERY-SEL-BRW OPEN QUERY SEL-BRW FOR EACH JOIN-TEMP ~
      WHERE JOIN-TEMP.Code2 = "XXX" NO-LOCK.
&Scoped-define TABLES-IN-QUERY-SEL-BRW JOIN-TEMP
&Scoped-define FIRST-TABLE-IN-QUERY-SEL-BRW JOIN-TEMP


/* Definitions for BROWSE SEL-BRW-2                                     */
&Scoped-define FIELDS-IN-QUERY-SEL-BRW-2 EXCL-TEMP.Code1 ~
EXCL-TEMP.Description 
&Scoped-define ENABLED-FIELDS-IN-QUERY-SEL-BRW-2 
&Scoped-define FIELD-PAIRS-IN-QUERY-SEL-BRW-2
&Scoped-define OPEN-QUERY-SEL-BRW-2 OPEN QUERY SEL-BRW-2 FOR EACH EXCL-TEMP ~
      WHERE EXCL-TEMP.Code2 = "" NO-LOCK.
&Scoped-define TABLES-IN-QUERY-SEL-BRW-2 EXCL-TEMP
&Scoped-define FIRST-TABLE-IN-QUERY-SEL-BRW-2 EXCL-TEMP


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}~
    ~{&OPEN-QUERY-SEL-BRW}~
    ~{&OPEN-QUERY-SEL-BRW-2}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS MAIN-BRW SEL-BRW B_SelectOne Btn_Exclude ~
SEL-BRW-2 Btn_Invert Btn-Reset Btn_Close 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn-Reset 
     LABEL "&Reset" 
     SIZE 10 BY 1.14 TOOLTIP "Move All rows back to main browse"
     FONT 1.

DEFINE BUTTON Btn_Close 
     LABEL "&Done" 
     SIZE 10 BY 1.14 TOOLTIP "Close"
     BGCOLOR 8 FONT 1.

DEFINE BUTTON Btn_Exclude 
     LABEL ">" 
     SIZE 5.6 BY 1.29 TOOLTIP "Move selected to Exclude"
     FONT 4.

DEFINE BUTTON Btn_Invert 
     LABEL "&Invert" 
     SIZE 10 BY 1.14 TOOLTIP "Invert selection"
     FONT 4.

DEFINE BUTTON B_DeSelectAll 
     LABEL "<<" 
     SIZE 5.6 BY 1.29 TOOLTIP "Remove All"
     FONT 4.

DEFINE BUTTON B_DeSelectAll-2 
     LABEL "<<" 
     SIZE 5.6 BY 1.29 TOOLTIP "Remove All"
     FONT 4.

DEFINE BUTTON B_DeSelectOne 
     LABEL "<" 
     SIZE 5.6 BY 1.29 TOOLTIP "Remove Selected"
     FONT 4.

DEFINE BUTTON B_DeSelectOne-2 
     LABEL "<" 
     SIZE 5.6 BY 1.29 TOOLTIP "Remove Selected"
     FONT 4.

DEFINE BUTTON B_SelectOne 
     LABEL ">" 
     SIZE 5.6 BY 1.29 TOOLTIP "Move selected to Join"
     FONT 4.

DEFINE RECTANGLE RECT-74
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 56 BY 18.76.

DEFINE RECTANGLE RECT-75
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 56 BY 8.91.

DEFINE RECTANGLE RECT-76
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 56 BY 9.24.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      PRDREP SCROLLING.

DEFINE QUERY SEL-BRW FOR 
      JOIN-TEMP SCROLLING.

DEFINE QUERY SEL-BRW-2 FOR 
      EXCL-TEMP SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW DISPLAY
      PRDREP.Code1 COLUMN-LABEL "Code"
      PRDREP.Description FORMAT "X(39)"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS MULTIPLE SIZE 53.2 BY 17.95
         BGCOLOR 15 FGCOLOR 1 FONT 4 TOOLTIP "Select one or more Product".

DEFINE BROWSE SEL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS SEL-BRW MAIN-FRAME _STRUCTURED
  QUERY SEL-BRW DISPLAY
      JOIN-TEMP.Code1 COLUMN-LABEL "Joins"
      JOIN-TEMP.Description FORMAT "X(39)"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 53 BY 8.1
         BGCOLOR 15 FGCOLOR 4 FONT 4.

DEFINE BROWSE SEL-BRW-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS SEL-BRW-2 MAIN-FRAME _STRUCTURED
  QUERY SEL-BRW-2 NO-LOCK DISPLAY
      EXCL-TEMP.Code1 COLUMN-LABEL "Exclude"
      EXCL-TEMP.Description FORMAT "X(39)"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 53 BY 8.43
         BGCOLOR 15 FGCOLOR 3 FONT 4.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     MAIN-BRW AT ROW 1.95 COL 3.2
     SEL-BRW AT ROW 1.95 COL 72.4
     B_SelectOne AT ROW 3.86 COL 61
     B_DeSelectOne AT ROW 5.29 COL 61
     B_DeSelectAll AT ROW 6.71 COL 61
     Btn_Exclude AT ROW 11.48 COL 61
     SEL-BRW-2 AT ROW 11.48 COL 72.4
     B_DeSelectOne-2 AT ROW 12.91 COL 61
     B_DeSelectAll-2 AT ROW 14.33 COL 61
     Btn_Invert AT ROW 16.19 COL 59.4
     Btn-Reset AT ROW 17.48 COL 59.4
     Btn_Close AT ROW 18.81 COL 59.4
     " Print Details" VIEW-AS TEXT
          SIZE 13 BY .7 AT ROW 1.19 COL 4
          FONT 4
     " Print as Others" VIEW-AS TEXT
          SIZE 15.4 BY .71 AT ROW 1.19 COL 73
          FONT 4
     RECT-74 AT ROW 1.52 COL 2
     RECT-75 AT ROW 1.52 COL 71
     " Do Not Print" VIEW-AS TEXT
          SIZE 13.8 BY .71 AT ROW 10.67 COL 73
          FONT 4
     RECT-76 AT ROW 11.05 COL 71
     SPACE(0.99) SKIP(0.27)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Joins For Production Reports".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: ALL-TEMP T "?" NO-UNDO ims PRDREP
      TABLE: EXCL-TEMP T "SHARED" NO-UNDO ims PRDREP
      TABLE: JOIN-TEMP T "SHARED" NO-UNDO ims PRDREP
      TABLE: SELECTED-TEMP T "?" NO-UNDO ims PRDREP
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW RECT-75 MAIN-FRAME */
/* BROWSE-TAB SEL-BRW MAIN-BRW MAIN-FRAME */
/* BROWSE-TAB SEL-BRW-2 Btn_Exclude MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON B_DeSelectAll IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_DeSelectAll-2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_DeSelectOne IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_DeSelectOne-2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-74 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-75 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-76 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.PRDREP"
     _Where[1]         = "ims.PRDREP.Type = PrdType
 AND PRDREP.Code1 = Code2
 AND PRDREP.Code2 <> ""XXX""
 AND PRDREP.Code2 <> """"
 AND PRDREP.Station_No = Integer(GC_Station)"
     _FldNameList[1]   > ims.PRDREP.Code1
"PRDREP.Code1" "Code" ? "character" ? ? ? ? ? ? no ?
     _FldNameList[2]   > ims.PRDREP.Description
"PRDREP.Description" ? "X(39)" "character" ? ? ? ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE SEL-BRW
/* Query rebuild information for BROWSE SEL-BRW
     _TblList          = "Temp-Tables.JOIN-TEMP"
     _Where[1]         = "Temp-Tables.JOIN-TEMP.Code2 = ""XXX"""
     _FldNameList[1]   > Temp-Tables.JOIN-TEMP.Code1
"JOIN-TEMP.Code1" "Joins" ? "character" ? ? ? ? ? ? no ?
     _FldNameList[2]   > Temp-Tables.JOIN-TEMP.Description
"JOIN-TEMP.Description" ? "X(39)" "character" ? ? ? ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE SEL-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE SEL-BRW-2
/* Query rebuild information for BROWSE SEL-BRW-2
     _TblList          = "Temp-Tables.EXCL-TEMP"
     _Options          = "NO-LOCK"
     _Where[1]         = "Temp-Tables.EXCL-TEMP.Code2 = """""
     _FldNameList[1]   > Temp-Tables.EXCL-TEMP.Code1
"EXCL-TEMP.Code1" "Exclude" ? "character" ? ? ? ? ? ? no ?
     _FldNameList[2]   > Temp-Tables.EXCL-TEMP.Description
"EXCL-TEMP.Description" ? "X(39)" "character" ? ? ? ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE SEL-BRW-2 */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON ENTRY OF FRAME MAIN-FRAME /* Joins For Production Reports */
DO:
 

DEF VAR COUNT    AS INT NO-UNDO.
DEF VAR ECOUNT   AS INT NO-UNDO.
DEF VAR I        AS INT NO-UNDO.
DEF VAR J        AS INT NO-UNDO.


ASSIGN COUNT = main-brw:NUM-SELECTED-ROWS
       I = 1.


ILOOP:
DO WHILE I <= COUNT:
    MAIN-BRW:FETCH-SELECTED-ROW(I).
       IF NOT CAN-FIND(JOIN-TEMP WHERE JOIN-TEMP.Code1 = PRDREP.CODE1 NO-LOCK) AND 
              NOT CAN-FIND(EXCL-TEMP WHERE EXCL-TEMP.Code1 = PRDREP.CODE1 NO-LOCK) THEN DO: 

        CREATE JOIN-TEMP.
        ASSIGN JOIN-TEMP.Code1 = PRDREP.CODE1
               JOIN-TEMP.DESCRIPTION = PRDREP.DESCRIPTION 
               JOIN-TEMP.TYPE = PrdType
               I = I + 1.
    END.
    ELSE DO:
        MESSAGE "Product already exists" VIEW-AS ALERT-BOX ERROR.
        LEAVE ILOOP.
    END.
       
 
   
END.
 OPEN QUERY SEL-BRW FOR EACH JOIN-TEMP WHERE JOIN-TEMP.TYPE = PrdType NO-LOCK.



ASSIGN ECOUNT = main-brw:NUM-SELECTED-ROWS
       J = 1.

JLOOP:
DO WHILE J <= ECOUNT:
    MAIN-BRW:FETCH-SELECTED-ROW(J).
    IF NOT CAN-FIND(EXCL-TEMP WHERE EXCL-TEMP.Code = PRDREP.CODE1 NO-LOCK) AND 
            NOT CAN-FIND(JOIN-TEMP WHERE JOIN-TEMP.Code = PRDREP.CODE1 NO-LOCK) THEN DO: 
        CREATE EXCL-TEMP.
        ASSIGN EXCL-TEMP.Code1 = PRDREP.CODE1
               EXCL-TEMP.DESCRIPTION = PRDREP.DESCRIPTION
               EXCL-TEMP.TYPE = PrdType
               J = J + 1.
    END.
    ELSE DO:
        MESSAGE "Product already exists" VIEW-AS ALERT-BOX ERROR.
        LEAVE JLOOP.
    END.
  
END.
OPEN QUERY SEL-BRW-2 FOR EACH EXCL-TEMP where EXCL-TEMP.TYPE = PrdType NO-LOCK.
OPEN QUERY MAIN-BRW FOR EACH PRDREP WHERE PRDREP.TYPE = PrdType AND PRDREP.STATION_No = Integer(GC_Station) AND PRDREP.CODE1 = PRDREP.CODE2 NO-LOCK.


END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Joins For Production Reports */
DO:
      
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn-Reset
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn-Reset MAIN-FRAME
ON CHOOSE OF Btn-Reset IN FRAME MAIN-FRAME /* Reset */
DO:
  
  FOR EACH JOIN-TEMP NO-LOCK:
        FIND FIRST PRDREP WHERE PRDREP.STATION_No = INTEGER(GC_Station) and PRDREP.TYPE = PrdType and PRDREP.CODE1 = JOIN-TEMP.CODE1 SHARE-LOCK.
        ASSIGN PRDREP.CODE2 = PRDREP.CODE1.
  END.

  FOR EACH EXCL-TEMP NO-LOCK:
        FIND FIRST PRDREP WHERE PRDREP.STATION_No = INTEGER(GC_Station) and PRDREP.TYPE = PrdType and PRDREP.CODE1 = EXCL-TEMP.CODE1 SHARE-LOCK.
        ASSIGN PRDREP.CODE2 = PRDREP.CODE1.
  END.
    
  
  FOR EACH JOIN-TEMP:
       DELETE JOIN-TEMP.
  END.
  
  
  FOR EACH EXCL-TEMP:
       DELETE EXCL-TEMP.
  END.



  OPEN QUERY SEL-BRW FOR EACH JOIN-TEMP WHERE JOIN-TEMP.TYPE = PrdType NO-LOCK.
  OPEN QUERY SEL-BRW-2 FOR EACH EXCL-TEMP WHERE EXCL-TEMP.TYPE = PrdType NO-LOCK.  
  OPEN QUERY MAIN-BRW FOR EACH PRDREP WHERE PRDREP.STATION_No = INTEGER(GC_Station) and PRDREP.TYPE = PrdType AND PRDREP.CODE1 = PRDREP.CODE2 NO-LOCK.
  
  IF AVAILABLE PRDREP THEN DO:
      REPOSITION MAIN-BRW TO ROW(1).
      MAIN-BRW:SELECT-FOCUSED-ROW().
  END.

  
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Exclude
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Exclude MAIN-FRAME
ON CHOOSE OF Btn_Exclude IN FRAME MAIN-FRAME /* > */
DO:
DEF VAR ECOUNT   AS INT NO-UNDO.
DEF VAR J       AS INT NO-UNDO.

ASSIGN ECOUNT = main-brw:NUM-SELECTED-ROWS
       J = 1.

JLOOP:
DO WHILE J <= ECOUNT:
    MAIN-BRW:FETCH-SELECTED-ROW(J).
    IF NOT CAN-FIND(EXCL-TEMP WHERE EXCL-TEMP.STATION_No = INTEGER(GC_Station) AND EXCL-TEMP.type = PrdType and EXCL-TEMP.Code = PRDREP.CODE1 NO-LOCK) AND 
            NOT CAN-FIND(JOIN-TEMP WHERE JOIN-TEMP.STATION_No = INTEGER(GC_Station) AND JOIN-TEMP.type = PrdType and JOIN-TEMP.Code = PRDREP.CODE1 NO-LOCK) THEN DO: 
        CREATE EXCL-TEMP.
        ASSIGN EXCL-TEMP.Code1 = PRDREP.CODE1
               EXCL-TEMP.DESCRIPTION = PRDREP.DESCRIPTION
               EXCL-TEMP.TYPE = PrdType
               EXCL-TEMP.STATION_No = INTEGER(GC_STATION)
               J = J + 1.
    END.
    ELSE DO:
        MESSAGE "Product already exists" VIEW-AS ALERT-BOX ERROR.
        LEAVE JLOOP.
    END.
    FIND CURRENT PRDREP.
    ASSIGN PRDREP.CODE2 = "".
    
END.
OPEN QUERY SEL-BRW-2 FOR EACH EXCL-TEMP where EXCL-TEMP.STATION_No = INTEGER(GC_Station) AND EXCL-TEMP.TYPE = PrdType NO-LOCK.

OPEN QUERY MAIN-BRW FOR EACH PRDREP WHERE PRDREP.STATION_No = INTEGER(GC_Station) and PRDREP.TYPE = PrdType AND PRDREP.CODE1 = PRDREP.CODE2 NO-LOCK.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Invert
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Invert MAIN-FRAME
ON CHOOSE OF Btn_Invert IN FRAME MAIN-FRAME /* Invert */
DO:

DEF VAR selCOUNT    AS INT NO-UNDO.
DEF VAR P           AS INT NO-UNDO.
DEF VAR s           AS INT NO-UNDO.
DEF VAR G           AS INT NO-UNDO.
DEF VAR cSelected   AS CHAR NO-UNDO.
DEF VAR cLastCode   AS CHAR NO-UNDO.

FOR EACH SELECTED-TEMP:
    DELETE SELECTED-TEMP.
END.

ASSIGN selCOUNT = main-brw:NUM-SELECTED-ROWS
       s = 1
       cSelected = "".
sel:       
DO WHILE s <= selCOUNT:
    MAIN-BRW:FETCH-SELECTED-ROW(s).
    ASSIGN  cSelected = cSelected + PRDREP.CODE1 + "|"
            s = s + 1.
end.

ASSIGN cLastCode = "".

FOR EACH PRDREP
    WHERE PRDREP.Type = PrdType
    AND PRDREP.Code1 = PRDREP.Code2
    AND PRDREP.Code2 <> "XXX"
    AND PRDREP.Code2 <> ""
    AND PRDREP.Station_No = Integer(GC_Station) NO-LOCK:    
    ASSIGN cLastCode = PRDREP.CODE1.

    REPOSITION MAIN-BRW TO RECID RECID(PRDREP).
    IF LOOKUP( cLastCode, cSelected, "|") = 0 THEN
      MAIN-BRW:SELECT-FOCUSED-ROW().
    ELSE
      MAIN-BRW:DESELECT-FOCUSED-ROW().
END.

REPOSITION MAIN-BRW TO ROW(1).

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_DeSelectAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_DeSelectAll MAIN-FRAME
ON CHOOSE OF B_DeSelectAll IN FRAME MAIN-FRAME /* << */
DO:
    
   FOR EACH JOIN-TEMP NO-LOCK:
        FIND PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_STATION) AND PRDREP.TYPE = PrdType and PRDREP.CODE1 = JOIN-TEMP.CODE1 SHARE-LOCK.
        ASSIGN PRDREP.CODE2 = PRDREP.CODE1.
   END.
  

  FOR EACH JOIN-TEMP:
       DELETE JOIN-TEMP.
  END.
  DISABLE B_DeSelectAll B_DeSelectOne 
           WITH FRAME MAIN-FRAME.
  OPEN QUERY SEL-BRW FOR EACH JOIN-TEMP WHERE JOIN-TEMP.STATION_NO = INTEGER(GC_STATION) AND JOIN-TEMP.TYPE = PrdType NO-LOCK.
  OPEN QUERY MAIN-BRW FOR EACH PRDREP WHERE PRDREP.STATION_No = INTEGER(GC_Station) and PRDREP.TYPE = PrdType AND PRDREP.CODE1 = PRDREP.CODE2 NO-LOCK.
  
  IF AVAILABLE PRDREP THEN DO:
      REPOSITION MAIN-BRW TO ROW(1).
      MAIN-BRW:SELECT-FOCUSED-ROW().
  END.
   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_DeSelectAll-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_DeSelectAll-2 MAIN-FRAME
ON CHOOSE OF B_DeSelectAll-2 IN FRAME MAIN-FRAME /* << */
DO:
    

    FOR EACH EXCL-TEMP NO-LOCK:
        FIND PRDREP WHERE PRDREP.STATION_No = INTEGER(GC_Station) and PRDREP.TYPE = PrdType and PRDREP.CODE1 = EXCL-TEMP.CODE1 SHARE-LOCK.
        ASSIGN PRDREP.CODE2 = PRDREP.CODE1.
   END.
   
 
   FOR EACH EXCL-TEMP:
       DELETE EXCL-TEMP.
   END.
   DISABLE B_DeSelectAll-2 B_DeSelectOne-2 
           WITH FRAME MAIN-FRAME.
  OPEN QUERY SEL-BRW-2 FOR EACH EXCL-TEMP NO-LOCK.
  OPEN QUERY MAIN-BRW FOR EACH PRDREP WHERE PRDREP.STATION_No = INTEGER(GC_Station) and PRDREP.TYPE = PrdType AND PRDREP.CODE1 = PRDREP.CODE2 NO-LOCK.
  
  IF AVAILABLE PRDREP THEN DO:
        REPOSITION MAIN-BRW TO ROW(1). 
        MAIN-BRW:SELECT-FOCUSED-ROW().
  END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_DeSelectOne
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_DeSelectOne MAIN-FRAME
ON CHOOSE OF B_DeSelectOne IN FRAME MAIN-FRAME /* < */
DO:

   DEF VAR vCurrent AS CHAR NO-UNDO. 
   
   IF AVAILABLE JOIN-TEMP THEN 
        ASSIGN LC_Work = JOIN-TEMP.Code1.
        
   FIND CURRENT JOIN-TEMP SHARE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE JOIN-TEMP THEN DO:
      FIND PRDREP WHERE PRDREP.STATION_No = INTEGER(GC_Station) and PRDREP.TYPE = PrdType AND PRDREP.CODE1 = JOIN-TEMP.CODE1 SHARE-LOCK.
      IF AVAILABLE PRDREP THEN
            ASSIGN PRDREP.CODE2 = PRDREP.CODE1
                 vCurrent = PRDREP.CODE1.
      DELETE JOIN-TEMP.
      OPEN QUERY SEL-BRW FOR EACH JOIN-TEMP WHERE JOIN-TEMP.STATION_No = INTEGER(GC_STATION) AND JOIN-TEMP.TYPE = PrdType NO-LOCK.
      FIND LAST JOIN-TEMP WHERE JOIN-TEMP.STATION_No = INTEGER(GC_STATION) AND JOIN-TEMP.TYPE = PrdType AND JOIN-TEMP.Code1 <= LC_Work NO-LOCK NO-ERROR.
   
          IF AVAILABLE JOIN-TEMP THEN
             REPOSITION SEL-BRW TO RECID RECID(JOIN-TEMP).
          ELSE 
             DISABLE B_DeSelectAll B_DeSelectOne WITH FRAME MAIN-FRAME.
   END.
   
 OPEN QUERY MAIN-BRW FOR EACH PRDREP WHERE PRDREP.STATION_No = INTEGER(GC_Station) and PRDREP.TYPE = PrdType AND PRDREP.CODE1 = PRDREP.CODE2 NO-LOCK.  
 FIND PRDREP WHERE PRDREP.STATION_No = INTEGER(GC_Station) and PRDREP.TYPE = PrdType AND PRDREP.CODE1 = vCurrent no-lock.
 REPOSITION MAIN-BRW TO RECID RECID(PRDREP).
 MAIN-BRW:SELECT-FOCUSED-ROW().
 REPOSITION MAIN-BRW TO ROW(1).
 REPOSITION SEL-BRW TO ROW(1).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_DeSelectOne-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_DeSelectOne-2 MAIN-FRAME
ON CHOOSE OF B_DeSelectOne-2 IN FRAME MAIN-FRAME /* < */
DO:

   DEF VAR eCurrent AS CHAR NO-UNDO.
   
   IF AVAILABLE EXCL-TEMP THEN 
       ASSIGN LC_Work = EXCL-TEMP.Code1.
       
   FIND CURRENT EXCL-TEMP SHARE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE EXCL-TEMP THEN DO:
      FIND PRDREP WHERE PRDREP.STATION_No = INTEGER(GC_Station) and PRDREP.TYPE = PrdType AND PRDREP.CODE1 = EXCL-TEMP.CODE1 SHARE-LOCK.
      IF AVAILABLE PRDREP THEN
            ASSIGN PRDREP.CODE2 = PRDREP.CODE1
                 eCurrent = PRDREP.CODE1.
      DELETE EXCL-TEMP.
      OPEN QUERY SEL-BRW-2 FOR EACH EXCL-TEMP NO-LOCK.
      FIND LAST EXCL-TEMP WHERE EXCL-TEMP.Code1 <= LC_Work NO-LOCK NO-ERROR.
      IF AVAILABLE EXCL-TEMP THEN
         REPOSITION SEL-BRW-2 TO RECID RECID(EXCL-TEMP).
      ELSE 
         DISABLE B_DeSelectAll-2 B_DeSelectOne-2 WITH FRAME MAIN-FRAME.
   END.
   
OPEN QUERY MAIN-BRW FOR EACH PRDREP WHERE PRDREP.STATION_No = INTEGER(GC_Station) and PRDREP.TYPE = PrdType AND PRDREP.CODE1 = PRDREP.CODE2 NO-LOCK.
FIND PRDREP WHERE PRDREP.STATION_No = INTEGER(GC_Station) and PRDREP.TYPE = PrdType AND PRDREP.CODE1 = eCurrent no-lock.
REPOSITION MAIN-BRW TO RECID RECID(PRDREP).
MAIN-BRW:SELECT-FOCUSED-ROW().
REPOSITION MAIN-BRW TO ROW(1).
REPOSITION SEL-BRW-2 TO ROW(1).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_SelectOne
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_SelectOne MAIN-FRAME
ON CHOOSE OF B_SelectOne IN FRAME MAIN-FRAME /* > */
DO:

DEF VAR iCount   AS INT NO-UNDO.
DEF VAR I       AS INT NO-UNDO.

ASSIGN iCount = main-brw:NUM-SELECTED-ROWS
       I = 1.

ILOOP:
DO WHILE I <= iCount:
    MAIN-BRW:FETCH-SELECTED-ROW(I).
       IF NOT CAN-FIND(JOIN-TEMP WHERE JOIN-TEMP.STATION_No = INTEGER(GC_Station) AND JOIN-TEMP.type = PrdType and JOIN-TEMP.Code1 = PRDREP.CODE1 NO-LOCK) AND 
          NOT CAN-FIND(EXCL-TEMP WHERE EXCL-TEMP.STATION_No = INTEGER(GC_Station) AND EXCL-TEMP.type = PrdType and EXCL-TEMP.Code1 = PRDREP.CODE1 NO-LOCK) THEN DO: 

        CREATE JOIN-TEMP.
        ASSIGN JOIN-TEMP.Code1 = PRDREP.CODE1
               JOIN-TEMP.DESCRIPTION = PRDREP.DESCRIPTION 
               JOIN-TEMP.TYPE = PrdType
               JOIN-TEMP.STATION_No = INTEGER(GC_Station)
               I = I + 1.
    END.
    ELSE DO:
        MESSAGE "Product already exists" VIEW-AS ALERT-BOX ERROR.
        LEAVE ILOOP.
    END.
    FIND CURRENT PRDREP. 
    ASSIGN PRDREP.CODE2 = "XXX".

END.

OPEN QUERY SEL-BRW FOR EACH JOIN-TEMP WHERE JOIN-TEMP.STATION_No = INTEGER(GC_Station) and JOIN-TEMP.TYPE = PrdType NO-LOCK.

OPEN QUERY MAIN-BRW FOR EACH PRDREP WHERE PRDREP.STATION_No = INTEGER(GC_Station) and PRDREP.TYPE = PrdType AND PRDREP.CODE1 = PRDREP.CODE2 NO-LOCK.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME SEL-BRW
&Scoped-define SELF-NAME SEL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-BRW MAIN-FRAME
ON ENTRY OF SEL-BRW IN FRAME MAIN-FRAME
DO:
  /* DISABLE B_SelectOne WITH FRAME MAIN-FRAME.*/
   APPLY "VALUE-CHANGED" TO SEL-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF SEL-BRW IN FRAME MAIN-FRAME
DO:
   IF B_DeSelectOne:SENSITIVE THEN
      APPLY "CHOOSE" TO B_DeSelectOne.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-BRW MAIN-FRAME
ON RETURN OF SEL-BRW IN FRAME MAIN-FRAME
DO:
   IF B_DeSelectOne:SENSITIVE THEN
      APPLY "CHOOSE" TO B_DeSelectOne.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-BRW MAIN-FRAME
ON VALUE-CHANGED OF SEL-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE JOIN-TEMP THEN DO:
      ENABLE B_DeSelectAll B_DeSelectOne WITH FRAME MAIN-FRAME.
      Disable B_DeSelectAll-2 B_DeSelectOne-2 WITH FRAME MAIN-FRAME.
      FIND PRDREP WHERE PRDREP.STATION_No = INTEGER(GC_STATION) AND PRDREP.TYPE = PrdType AND PRDREP.CODE1 = JOIN-TEMP.Code1 NO-LOCK NO-ERROR.
   END.
   ELSE DO:
      DISABLE B_DeSelectAll B_DeSelectOne WITH FRAME MAIN-FRAME.
      ENABLE B_DeSelectAll-2 B_DeSelectOne-2 WITH FRAME MAIN-FRAME.
   END.
   
   

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME SEL-BRW-2
&Scoped-define SELF-NAME SEL-BRW-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-BRW-2 MAIN-FRAME
ON ENTRY OF SEL-BRW-2 IN FRAME MAIN-FRAME
DO:
  /* DISABLE B_SelectOne WITH FRAME MAIN-FRAME.*/
   APPLY "VALUE-CHANGED" TO SEL-BRW-2.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-BRW-2 MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF SEL-BRW-2 IN FRAME MAIN-FRAME
DO:
   IF B_DeSelectOne-2:SENSITIVE THEN
      APPLY "CHOOSE" TO B_DeSelectOne-2.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-BRW-2 MAIN-FRAME
ON RETURN OF SEL-BRW-2 IN FRAME MAIN-FRAME
DO:
   IF B_DeSelectOne-2:SENSITIVE THEN
      APPLY "CHOOSE" TO B_DeSelectOne-2.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-BRW-2 MAIN-FRAME
ON VALUE-CHANGED OF SEL-BRW-2 IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE EXCL-TEMP THEN DO:
      ENABLE B_DeSelectAll-2 B_DeSelectOne-2 WITH FRAME MAIN-FRAME.
      disable B_DeSelectAll B_DeSelectOne WITH FRAME MAIN-FRAME.
      FIND PRDREP WHERE PRDREP.TYPE = PrdType AND PRDREP.CODE1 = EXCL-TEMP.Code1 NO-LOCK NO-ERROR.
     
   END.
   ELSE DO:
      DISABLE B_DeSelectAll-2 B_DeSelectOne-2 WITH FRAME MAIN-FRAME.
      ENABLE B_DeSelectAll B_DeSelectOne WITH FRAME MAIN-FRAME.
   END.
   
    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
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
  ENABLE MAIN-BRW SEL-BRW B_SelectOne Btn_Exclude SEL-BRW-2 Btn_Invert 
         Btn-Reset Btn_Close 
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
   IF AVAILABLE ALL-TEMP THEN 
      DELETE ALL-TEMP.
   
   ASSIGN PCOUNT = 0.
   FOR EACH PRDREP WHERE ims.PRDREP.Type = PrdType and PRDREP.STATION_No = INTEGER (GC_Station) AND PRDREP.CODE2 <> "XXX" AND PRDREP.CODE2 <>"" NO-LOCK:
              CREATE ALL-TEMP.
              ASSIGN ALL-TEMP.CODE1 = PRDREP.Code1
                     PCOUNT = PCOUNT + 1.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


