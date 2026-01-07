&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
/*------------------------------------------------------------------------
  File:         FLDSelect.w
  Description:  Field Selection program
  Author:   Wassim EL-Deek
  Created:  03/05/2000
  
------------------------------------------------------------------------*/


{incl\sysvar.i}
{incl\Dialog.i}
{incl\GetProg.i}

/* ***************************  Definitions  ************************** */


&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    DEF INPUT  PARAMETER FldList   AS      CHAR NO-UNDO.
    DEF OUTPUT PARAMETER SEL-LIST  AS      CHAR NO-UNDO.
    DEF OUTPUT PARAMETER GRP-LIST  AS      CHAR NO-UNDO.
    DEF OUTPUT PARAMETER Amnts-Lst AS      CHAR NO-UNDO.  
&ELSE
{incl\UIBisRUN.i}
    DEF VAR FldList      AS  CHAR    NO-UNDO.
    DEF VAR SEL-List     AS  CHAR    NO-UNDO.
    DEF VAR GRP-LIST     AS  CHAR    NO-UNDO.
    DEF VAR Amnts-Lst    AS  CHAR    NO-UNDO.
    ASSIGN FldList = "Insured,1,Health Care,1,Doctor,1,CNSS,1,Cover,1,Claim Year,1,Date Declared,1,Date Occured,1,Claimed Amnt,0,Cklaimant,1,Not Covered,0,Deductible,0,Discount,0,SSShare,0,Network,1,Status,1,vvv,1,rrrr,1".
&ENDIF 


/* Local Variable Definitions ---                                       */

DEF VAR I       AS INT     NO-UNDO.
DEF VAR SELC    AS INT     NO-UNDO  INIT 0.
DEF VAR GRPCount AS INT    NO-UNDO  INIT 0. 
DEF VAR ONEDONE AS LOG     NO-UNDO  INIT FALSE. 

DEF TEMP-TABLE FLD-TBL
    FIELD FLD-NUMB  AS  INT
    FIELD FLD-VIS   AS  LOG INIT TRUE
    FIELD FLD-Grpble AS  LOG INIT FALSE
    FIELD FLD-NAME  AS  CHAR FORMAT "X(40)"
  INDEX FLD-NAME IS UNIQUE PRIMARY FLD-NUMB ASCENDING.

DEF TEMP-TABLE SEL-FIELDS
    FIELD FLD-NUMB  AS  INT
    FIELD FLD-POS   AS  INT
    FIELD FLD-Grpble AS  LOG INIT FALSE             /* non-grple flds. are the Amnt. Flds. */
    FIELD FLD-NAME  AS  CHAR FORMAT "X(40)"
  INDEX SEL-INDEX IS UNIQUE PRIMARY FLD-NUMB ASCENDING.

DEF TEMP-TABLE GROUP-FLDS
    FIELD FLD-NUMB  AS  INT
    FIELD FLD-NAME  AS  CHAR FORMAT "X(40)"
  INDEX GRP-INDEX IS UNIQUE PRIMARY FLD-NUMB ASCENDING.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame
&Scoped-define BROWSE-NAME BRW-FIELDS

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES FLD-TBL GROUP-FLDS SEL-FIELDS

/* Definitions for BROWSE BRW-FIELDS                                    */
&Scoped-define FIELDS-IN-QUERY-BRW-FIELDS FLD-TBL.FLD-NAME   
&Scoped-define ENABLED-FIELDS-IN-QUERY-BRW-FIELDS   
&Scoped-define FIELD-PAIRS-IN-QUERY-BRW-FIELDS
&Scoped-define SELF-NAME BRW-FIELDS
&Scoped-define OPEN-QUERY-BRW-FIELDS OPEN QUERY {&SELF-NAME} FOR EACH FLD-TBL NO-LOCK.
&Scoped-define TABLES-IN-QUERY-BRW-FIELDS FLD-TBL
&Scoped-define FIRST-TABLE-IN-QUERY-BRW-FIELDS FLD-TBL


/* Definitions for BROWSE BRW-Grp                                       */
&Scoped-define FIELDS-IN-QUERY-BRW-Grp GROUP-FLDS.FLD-NAME   
&Scoped-define ENABLED-FIELDS-IN-QUERY-BRW-Grp   
&Scoped-define FIELD-PAIRS-IN-QUERY-BRW-Grp
&Scoped-define SELF-NAME BRW-Grp
&Scoped-define OPEN-QUERY-BRW-Grp OPEN QUERY {&SELF-NAME} FOR EACH GROUP-FLDS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-BRW-Grp GROUP-FLDS
&Scoped-define FIRST-TABLE-IN-QUERY-BRW-Grp GROUP-FLDS


/* Definitions for BROWSE BRW-SELEC                                     */
&Scoped-define FIELDS-IN-QUERY-BRW-SELEC SEL-FIELDS.FLD-NAME   
&Scoped-define ENABLED-FIELDS-IN-QUERY-BRW-SELEC   
&Scoped-define FIELD-PAIRS-IN-QUERY-BRW-SELEC
&Scoped-define SELF-NAME BRW-SELEC
&Scoped-define OPEN-QUERY-BRW-SELEC OPEN QUERY {&SELF-NAME} FOR EACH SEL-FIELDS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-BRW-SELEC SEL-FIELDS
&Scoped-define FIRST-TABLE-IN-QUERY-BRW-SELEC SEL-FIELDS


/* Definitions for DIALOG-BOX Dialog-Frame                              */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Dialog-Frame ~
    ~{&OPEN-QUERY-BRW-FIELDS}~
    ~{&OPEN-QUERY-BRW-Grp}~
    ~{&OPEN-QUERY-BRW-SELEC}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS RECT-1 RECT-2 BRW-SELEC BRW-FIELDS ~
B_SelectOne Btn-Done Btn_Cancel FL-GRP 
&Scoped-Define DISPLAYED-OBJECTS FL-GRP 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-4 B_SelectGrp B_SelectOne B_DeSelectGrp B_DeAllGrp ~
B_DeSelectOne B_DeSelectAll 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn-Done 
     LABEL "&Done" 
     SIZE 10.8 BY 1.29.

DEFINE BUTTON Btn_Cancel AUTO-END-KEY DEFAULT 
     LABEL "Cancel" 
     SIZE 11 BY 1.29
     BGCOLOR 8 .

DEFINE BUTTON Btn_OK AUTO-GO 
     LABEL "&Done" 
     SIZE 14.8 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON B_DeAllGrp 
     LABEL "<<<" 
     SIZE 5.6 BY 1.29 TOOLTIP "Remove All"
     FONT 4.

DEFINE BUTTON B_DeSelectAll 
     LABEL "<<<" 
     SIZE 5.6 BY 1.29 TOOLTIP "Remove All"
     FONT 4.

DEFINE BUTTON B_DeSelectGrp 
     LABEL "<" 
     SIZE 5.6 BY 1.29 TOOLTIP "Remove Selected"
     FONT 4.

DEFINE BUTTON B_DeSelectOne 
     LABEL "<" 
     SIZE 5.6 BY 1.29 TOOLTIP "Remove Selected"
     FONT 4.

DEFINE BUTTON B_SelectGrp 
     LABEL ">>>" 
     SIZE 5.6 BY 1.29 TOOLTIP "Move selected to Join"
     FONT 4.

DEFINE BUTTON B_SelectOne 
     LABEL ">>>" 
     SIZE 5.6 BY 1.29 TOOLTIP "Move selected to Join"
     FONT 4.

DEFINE VARIABLE FL-GRP AS CHARACTER FORMAT "X(256)":U INITIAL "Group By :" 
      VIEW-AS TEXT 
     SIZE 13.2 BY .62
     FONT 6 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 38.8 BY 13.14.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 38.4 BY 13.05.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 33.6 BY 7.91.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY BRW-FIELDS FOR 
      FLD-TBL SCROLLING.

DEFINE QUERY BRW-Grp FOR 
      GROUP-FLDS SCROLLING.

DEFINE QUERY BRW-SELEC FOR 
      SEL-FIELDS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE BRW-FIELDS
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS BRW-FIELDS Dialog-Frame _FREEFORM
  QUERY BRW-FIELDS DISPLAY
      FLD-TBL.FLD-NAME
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS MULTIPLE SIZE 35.4 BY 12.14.

DEFINE BROWSE BRW-Grp
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS BRW-Grp Dialog-Frame _FREEFORM
  QUERY BRW-Grp DISPLAY
      GROUP-FLDS.FLD-NAME
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 30.6 BY 7.

DEFINE BROWSE BRW-SELEC
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS BRW-SELEC Dialog-Frame _FREEFORM
  QUERY BRW-SELEC DISPLAY
      SEL-FIELDS.FLD-NAME
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 34.6 BY 12.14.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     BRW-SELEC AT ROW 2.48 COL 56.6
     BRW-FIELDS AT ROW 2.52 COL 3.6
     BRW-Grp AT ROW 2.52 COL 107.6
     B_SelectGrp AT ROW 2.57 COL 93.4
     B_SelectOne AT ROW 2.62 COL 41.4
     B_DeSelectGrp AT ROW 5.62 COL 99.4
     B_DeAllGrp AT ROW 7.1 COL 99.4
     B_DeSelectOne AT ROW 7.38 COL 47.8
     B_DeSelectAll AT ROW 8.86 COL 47.8
     Btn_OK AT ROW 11.52 COL 110.6
     Btn-Done AT ROW 11.91 COL 42.4
     Btn_Cancel AT ROW 13.52 COL 42.2
     FL-GRP AT ROW 1.76 COL 106 COLON-ALIGNED NO-LABEL
     "Available Fields :" VIEW-AS TEXT
          SIZE 19.6 BY .95 AT ROW 1.48 COL 4.4
          FONT 6
     "Selected Fields :" VIEW-AS TEXT
          SIZE 19.6 BY .91 AT ROW 1.52 COL 55.6
          FONT 6
     RECT-1 AT ROW 2 COL 1.8
     RECT-2 AT ROW 2.05 COL 54.4
     RECT-3 AT ROW 2.1 COL 106.2
     SPACE(0.79) SKIP(5.50)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Fields Selection"
         DEFAULT-BUTTON Btn_OK CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Other Settings: COMPILE
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Dialog-Frame
                                                                        */
/* BROWSE-TAB BRW-SELEC RECT-3 Dialog-Frame */
/* BROWSE-TAB BRW-FIELDS BRW-SELEC Dialog-Frame */
/* BROWSE-TAB BRW-Grp BRW-FIELDS Dialog-Frame */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR BROWSE BRW-Grp IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
ASSIGN 
       BRW-Grp:HIDDEN  IN FRAME Dialog-Frame            = TRUE.

/* SETTINGS FOR BUTTON Btn_OK IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
ASSIGN 
       Btn_OK:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR BUTTON B_DeAllGrp IN FRAME Dialog-Frame
   NO-ENABLE 4                                                          */
ASSIGN 
       B_DeAllGrp:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR BUTTON B_DeSelectAll IN FRAME Dialog-Frame
   NO-ENABLE 4                                                          */
/* SETTINGS FOR BUTTON B_DeSelectGrp IN FRAME Dialog-Frame
   NO-ENABLE 4                                                          */
ASSIGN 
       B_DeSelectGrp:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR BUTTON B_DeSelectOne IN FRAME Dialog-Frame
   NO-ENABLE 4                                                          */
/* SETTINGS FOR BUTTON B_SelectGrp IN FRAME Dialog-Frame
   NO-ENABLE 4                                                          */
ASSIGN 
       B_SelectGrp:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR BUTTON B_SelectOne IN FRAME Dialog-Frame
   4                                                                    */
/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
ASSIGN 
       RECT-3:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE BRW-FIELDS
/* Query rebuild information for BROWSE BRW-FIELDS
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH FLD-TBL NO-LOCK.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE BRW-FIELDS */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE BRW-Grp
/* Query rebuild information for BROWSE BRW-Grp
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH GROUP-FLDS NO-LOCK.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE BRW-Grp */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE BRW-SELEC
/* Query rebuild information for BROWSE BRW-SELEC
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH SEL-FIELDS NO-LOCK.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE BRW-SELEC */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON ENTRY OF FRAME Dialog-Frame /* Fields Selection */
DO:
  HIDE FL-GRP.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Fields Selection */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME BRW-Grp
&Scoped-define SELF-NAME BRW-Grp
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BRW-Grp Dialog-Frame
ON MOUSE-SELECT-UP OF BRW-Grp IN FRAME Dialog-Frame
DO:
  /*B_DeSelectAll:SENSITIVE = TRUE.
  B_DESELECTONE:SENSITIVE = TRUE.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME BRW-SELEC
&Scoped-define SELF-NAME BRW-SELEC
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BRW-SELEC Dialog-Frame
ON MOUSE-SELECT-UP OF BRW-SELEC IN FRAME Dialog-Frame
DO:
    IF NOT ONEDONE THEN
        ASSIGN  B_DeSelectAll:SENSITIVE = TRUE
                B_DESELECTONE:SENSITIVE = TRUE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn-Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn-Done Dialog-Frame
ON CHOOSE OF Btn-Done IN FRAME Dialog-Frame /* Done */
DO: 
    DEF VAR J       AS INT NO-UNDO.
    DEF VAR ISITOK  AS LOG NO-UNDO.
    
    FIND FIRST SEL-FIELDS NO-LOCK NO-ERROR.
    FIND NEXT SEL-FIELDS NO-LOCK NO-ERROR.
    FIND NEXT SEL-FIELDS NO-LOCK NO-ERROR.
    IF NOT AVAILABLE SEL-FIELDS THEN
        ASSIGN ISITOK = FALSE.
    ELSE ASSIGN ISITOK = TRUE.
    
    IF NOT ISITOK THEN DO:
        MESSAGE "Pls. select at least 3 fields" VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
    END.
    ELSE DO:
           ASSIGN ONEDONE = TRUE
           BRW-FIELDS:SENSITIVE = FALSE
           B_SelectOne:SENSITIVE = FALSE
           B_DeSelectOne:SENSITIVE = FALSE
           B_DeSelectAll:SENSITIVE = FALSE
           
           B_SelectGrp:HIDDEN = FALSE
           B_SelectGrp:SENSITIVE = TRUE
           B_DeSelectGrp:HIDDEN = FALSE
           B_DeSelectGrp:SENSITIVE = TRUE
           B_DeAllGrp:HIDDEN = FALSE
           B_DeAllGrp:SENSITIVE = TRUE
           FL-GRP:HIDDEN = FALSE
           BRW-GRP:HIDDEN = FALSE
           BRW-GRP:SENSITIVE = TRUE
           Btn_OK:HIDDEN = FALSE
           Btn_OK:SENSITIVE = TRUE.
          
        
        ASSIGN J = 0
               Amnts-Lst = "".
        FOR EACH SEL-FIELDS NO-LOCK:
            ASSIGN J = J + 1.
            IF NOT(SEL-FIELDS.FLD-Grpble) THEN DO:
                ASSIGN Amnts-Lst = Amnts-Lst + STRING(J) + ",".
            END.
        END.
        ASSIGN Amnts-Lst = SUBSTRING(Amnts-Lst,1,LENGTH(Amnts-Lst) - 1).
        
        {&Self-Name}:SENSITIVE = FALSE.
    END.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Dialog-Frame
ON CHOOSE OF Btn_OK IN FRAME Dialog-Frame /* Done */
DO:
    FOR EACH SEL-FIELDS NO-LOCK:
        ASSIGN SEL-LIST = SEL-LIST + STRING(SEL-FIELDS.FLD-NAME) + ",".
    END.
    ASSIGN SEL-LIST = SUBSTRING(SEL-LIST,1,LENGTH(SEL-LIST) - 1).

    FOR EACH GROUP-FLDS NO-LOCK:
        ASSIGN GRP-LIST = GRP-LIST + STRING(GROUP-FLDS.FLD-NAME) + ",".
    END.
    ASSIGN GRP-LIST = SUBSTRING(GRP-LIST,1,LENGTH(GRP-LIST) - 1).
    IF NUM-ENTRIES(GRP-LIST) > 3 THEN DO:
        MESSAGE "A Maximum of 3 fields is allowed !" VIEW-AS ALERT-BOX ERROR.
        ASSIGN GRP-LIST = "".
        RETURN NO-APPLY.
    END.
    ELSE DO:
        ENABLE ALL WITH FRAME {&FRAME-NAME}.
        MESSAGE SEL-LIST SKIP(1)
                GRP-lIST.
    END.
        
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_DeAllGrp
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_DeAllGrp Dialog-Frame
ON CHOOSE OF B_DeAllGrp IN FRAME Dialog-Frame /* <<< */
DO:

    FOR EACH GROUP-FLDS:
        DELETE GROUP-FLDS.
    END.
    ASSIGN GRPCount = 0.
    OPEN QUERY BRW-GRP FOR EACH GROUP-FLDS NO-LOCK.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_DeSelectAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_DeSelectAll Dialog-Frame
ON CHOOSE OF B_DeSelectAll IN FRAME Dialog-Frame /* <<< */
DO:

    FOR EACH SEL-FIELDS:
        FIND FIRST FLD-TBL WHERE FLD-TBL.FLD-NAME = SEL-FIELDS.FLD-NAME NO-ERROR.
        IF AVAILABLE FLD-TBL THEN
            ASSIGN FLD-TBL.FLD-VIS = TRUE
                   SELC = 0 .
        DELETE SEL-FIELDS.
    END.
    OPEN QUERY BRW-FIELDS FOR EACH FLD-TBL WHERE FLD-TBL.FLD-VIS = TRUE NO-LOCK.
    OPEN QUERY BRW-SELEC FOR EACH SEL-FIELDS NO-LOCK.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_DeSelectGrp
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_DeSelectGrp Dialog-Frame
ON CHOOSE OF B_DeSelectGrp IN FRAME Dialog-Frame /* < */
DO:
   
DEF VAR THENUMB AS INT NO-UNDO.
      
FIND CURRENT GROUP-FLDS NO-WAIT NO-ERROR.
IF AVAILABLE GROUP-FLDS THEN DO:
   ASSIGN THENUMB = GROUP-FLDS.FLD-NUMB.
    
   DELETE GROUP-FLDS.
   ASSIGN GRPCount = GRPCount - 1.
      
   FOR EACH GROUP-FLDS WHERE GROUP-FLDS.FLD-NUMB > THENUMB:
       ASSIGN GROUP-FLDS.FLD-NUMB = GROUP-FLDS.FLD-NUMB - 1. 
   END.
END.
OPEN QUERY BRW-GRP FOR EACH GROUP-FLDS NO-LOCK.
    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_DeSelectOne
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_DeSelectOne Dialog-Frame
ON CHOOSE OF B_DeSelectOne IN FRAME Dialog-Frame /* < */
DO:
   
DEF VAR THENUMB AS INT NO-UNDO.
      
FIND CURRENT SEL-FIELDS NO-WAIT NO-ERROR.
IF AVAILABLE SEL-FIELDS THEN DO:
   ASSIGN THENUMB = SEL-FIELDS.FLD-NUMB.
    
   FIND FIRST FLD-TBL WHERE FLD-TBL.FLD-NAME = SEL-FIELDS.FLD-NAME NO-ERROR.
   DELETE SEL-FIELDS.
   IF AVAILABLE FLD-TBL THEN
       ASSIGN FLD-TBL.FLD-VIS = TRUE
              SELC = SELC - 1.
      
   FOR EACH SEL-FIELDS WHERE SEL-FIELDS.FLD-NUMB > THENUMB:
       ASSIGN SEL-FIELDS.FLD-NUMB = SEL-FIELDS.FLD-NUMB - 1. 
   END.
END.
OPEN QUERY BRW-FIELDS FOR EACH FLD-TBL WHERE FLD-TBL.FLD-VIS = TRUE NO-LOCK.
OPEN QUERY BRW-SELEC FOR EACH SEL-FIELDS NO-LOCK.
    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_SelectGrp
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_SelectGrp Dialog-Frame
ON CHOOSE OF B_SelectGrp IN FRAME Dialog-Frame /* >>> */
DO:

DEF VAR COUNT   AS INT NO-UNDO.
DEF VAR I       AS INT NO-UNDO.


ASSIGN COUNT = BRW-SELEC:NUM-SELECTED-ROWS
       I = 1.
       
ILOOP:
DO WHILE I <= COUNT:
   BRW-SELEC:FETCH-SELECTED-ROW(I).

   IF NOT CAN-FIND(GROUP-FLDS WHERE GROUP-FLDS.FLD-NAME = SEL-FIELDS.FLD-NAME NO-LOCK) 
                AND SEL-FIELDS.FLD-Grpble AND GRPCount < 3 THEN DO:
        ASSIGN GRPCount = GRPCount + 1 .
        CREATE GROUP-FLDS.
        ASSIGN GROUP-FLDS.FLD-NAME = SEL-FIELDS.FLD-NAME
               GROUP-FLDS.FLD-NUMB = GRPCount
               I = I + 1.  
    END.
    ELSE DO:
        IF GRPCount >= 3 THEN
            MESSAGE "Maximum grouping level is 3!" VIEW-AS ALERT-BOX ERROR.
        ELSE
            IF NOT SEL-FIELDS.FLD-Grpble THEN
                MESSAGE "Field cannot be used in grouping!" VIEW-AS ALERT-BOX ERROR.
            ELSE
                MESSAGE "Group By Field already exists" VIEW-AS ALERT-BOX ERROR.
        LEAVE ILOOP.
    END.
END.

OPEN QUERY BRW-GRP FOR EACH GROUP-FLDS NO-LOCK.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_SelectOne
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_SelectOne Dialog-Frame
ON CHOOSE OF B_SelectOne IN FRAME Dialog-Frame /* >>> */
DO:

DEF VAR COUNT   AS INT NO-UNDO.
DEF VAR I       AS INT NO-UNDO.


ASSIGN COUNT = BRW-FIELDS:NUM-SELECTED-ROWS
       I = 1.
       
ILOOP:
DO WHILE I <= COUNT:
   BRW-FIELDS:FETCH-SELECTED-ROW(I).

   IF NOT CAN-FIND(SEL-FIELDS WHERE SEL-FIELDS.FLD-NAME = FLD-TBL.FLD-NAME NO-LOCK) THEN DO:
        ASSIGN FLD-TBL.FLD-VIS = FALSE
               SELC = SELC + 1 .
        CREATE SEL-FIELDS.
        ASSIGN SEL-FIELDS.FLD-NAME = FLD-TBL.FLD-NAME
               SEL-FIELDS.FLD-POS  = FLD-TBL.FLD-NUMB
               SEL-FIELDS.FLD-Grpble = FLD-TBL.FLD-Grpble
               SEL-FIELDS.FLD-NUMB = SELC
               I = I + 1.  
    END.
    ELSE DO:
        MESSAGE "Product already exists" VIEW-AS ALERT-BOX ERROR.
        LEAVE ILOOP.
    END.
END.

OPEN QUERY BRW-SELEC FOR EACH SEL-FIELDS NO-LOCK.

OPEN QUERY BRW-FIELDS FOR EACH FLD-TBL WHERE FLD-TBL.FLD-VIS = TRUE NO-LOCK.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME BRW-FIELDS
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Dialog-Frame 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   
   DO I = 1 TO NUM-ENTRIES(FLDLIST) BY 2:
       CREATE FLD-TBL.
          ASSIGN FLD-TBL.FLD-NUMB = I
                 FLD-TBL.FLD-Grpble = IF ENTRY(I + 1,FLDLIST) = "1" THEN YES ELSE NO
                 FLD-TBL.FLD-NAME = ENTRY(I,FLDLIST).
   END.
  
  RUN enable_UI.
  WAIT-FOR CHOOSE OF Btn_Cancel 
        OR CHOOSE OF Btn_OK IN FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Dialog-Frame _DEFAULT-DISABLE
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
  HIDE FRAME Dialog-Frame.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Dialog-Frame _DEFAULT-ENABLE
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
  DISPLAY FL-GRP 
      WITH FRAME Dialog-Frame.
  ENABLE RECT-1 RECT-2 BRW-SELEC BRW-FIELDS B_SelectOne Btn-Done Btn_Cancel 
         FL-GRP 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


