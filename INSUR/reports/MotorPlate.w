&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-frame 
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
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */
/*DEF VAR cPlate AS char NO-UNDO.*/
&SCOPED-DEFINE MOTOR-OB       "MBI,MBO"
&SCOPED-DEFINE MOTOR-PRIVATE  "1,7"

DEF VAR LC_FILENAME AS CHAR NO-UNDO.
DEF VAR cPlateKey AS CHAR NO-UNDO.
DEF VAR i AS INT NO-UNDO.
DEF VAR j AS INT NO-UNDO.
DEF VAR dExpiry AS DATE NO-UNDO.
/*DEF VAR iNbr AS INT NO-UNDO.
DEF VAR iNbrAll AS INT NO-UNDO.
DEF VAR iTotNbr AS INT NO-UNDO.*/
DEF VAR iPlate AS DEC NO-UNDO.
DEF VAR zPlate AS CHAR NO-UNDO.
DEF VAR lError AS LOG NO-UNDO.
/*DEF VAR iPlateFrom AS DEC NO-UNDO.
DEF VAR iPlateTo AS DEC NO-UNDO.*/
DEF VAR cMthList AS CHAR NO-UNDO.

{&MOTOR-OBLIGATORY}
DEF TEMP-TABLE T-MOTOR NO-UNDO
    FIELD Agency   AS CHAR
    FIELD Agent    AS CHAR
    FIELD Product LIKE POLCOM.Product
    FIELD Policy_no LIKE POLCOM.Policy_No
    FIELD Pol_SerNo LIKE POLCOM.Pol_SerNo
    FIELD PolicyName LIKE POLCOM.PolicyName
    FIELD Inception LIKE POLCOM.Inception
    FIELD Expiry LIKE POLCOM.Expiry
    FIELD STATUS_Code LIKE POLCOM.Status_Code
    FIELD BrandName LIKE SMAMVI.BrandName 
    FIELD PlateNo  LIKE SMAMVI.PlateNo 
    FIELD YearMade LIKE SMAMVI.YearMade
    FIELD iPlate   AS DEC FORMAT ">>>>>>>>9"
    FIELD zPlate   AS CHAR FORMAT "X(1)"
    FIELD cAddress AS CHAR 
    FIELD lBad   AS LOG FORMAT "yes/"
    FIELD lPrint AS LOG 
    FIELD PhoneNos AS CHAR
    FIELD Month    AS CHAR
    INDEX T-MOTOR Product Policy_No
    INDEX T-Plate iPlate
    INDEX T-EXPIRY Expiry DESCENDING
                  Product Policy_No
    INDEX T-MONTH Month Agency Agent Product Policy_No.

DEF TEMP-TABLE T-MEC NO-UNDO
    FIELD NFROM  AS INT
    FIELD NTO    AS INT
    FIELD CCODE  AS CHAR
    FIELD CMONTH AS CHAR
    INDEX NTO NTO
    INDEX NFROM NFROM.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-frame

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS BTN_Create MONTHS_LIST Btn_Cancel iNbrAll ~
iNbr iTotNbr RECT-1 
&Scoped-Define DISPLAYED-OBJECTS MONTHS_LIST iNbrAll iNbr iTotNbr 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON BTN_Create 
     LABEL "Create DB" 
     SIZE 15 BY 1.14.

DEFINE BUTTON Btn_OK AUTO-GO 
     LABEL "OK" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE MONTHS_LIST AS CHARACTER FORMAT "X(256)":U 
     LABEL "Month(s)" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 26 BY 1 NO-UNDO.

DEFINE VARIABLE cPlate AS CHARACTER FORMAT "X(5)":U 
     LABEL "Zone Codes" 
     VIEW-AS FILL-IN 
     SIZE 15 BY 1 NO-UNDO.

DEFINE VARIABLE iNbr AS INTEGER FORMAT ">>>,>>>,>>9":U INITIAL 0 
     LABEL "Vehicule Found" 
      VIEW-AS TEXT 
     SIZE 14 BY .71
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE iNbrAll AS INTEGER FORMAT ">>>,>>>,>>9":U INITIAL 0 
     LABEL "Nbr. Extracted" 
      VIEW-AS TEXT 
     SIZE 14 BY .71
     BGCOLOR 15 FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE iPlateFrom AS DECIMAL FORMAT ">>>,>>>,>>9":U INITIAL 0 
     LABEL "From PlateNo" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1 NO-UNDO.

DEFINE VARIABLE iPlateTo AS DECIMAL FORMAT ">>>,>>>,>>9":U INITIAL 0 
     LABEL "To PlateNo" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1 NO-UNDO.

DEFINE VARIABLE iTotNbr AS INTEGER FORMAT ">>>,>>>,>>9":U INITIAL 0 
     LABEL "Total Found" 
      VIEW-AS TEXT 
     SIZE 14 BY .71
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 63 BY 2.19.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-frame
     BTN_Create AT ROW 1.71 COL 66
     cPlate AT ROW 3.38 COL 63 COLON-ALIGNED
     iPlateFrom AT ROW 4.71 COL 63 COLON-ALIGNED
     MONTHS_LIST AT ROW 5.1 COL 19 COLON-ALIGNED
     iPlateTo AT ROW 5.91 COL 63 COLON-ALIGNED
     Btn_OK AT ROW 7.67 COL 67
     Btn_Cancel AT ROW 8.91 COL 67
     iNbrAll AT ROW 2.19 COL 19 COLON-ALIGNED
     iNbr AT ROW 8.33 COL 19 COLON-ALIGNED
     iTotNbr AT ROW 8.38 COL 47 COLON-ALIGNED
     RECT-1 AT ROW 7.67 COL 3
     SPACE(16.59) SKIP(0.56)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "<Motor plate numbers >"
         DEFAULT-BUTTON Btn_OK CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Other Settings: COMPILE
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-frame
                                                                        */
ASSIGN 
       FRAME Main-frame:SCROLLABLE       = FALSE
       FRAME Main-frame:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Btn_OK IN FRAME Main-frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cPlate IN FRAME Main-frame
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cPlate:HIDDEN IN FRAME Main-frame           = TRUE.

/* SETTINGS FOR FILL-IN iPlateFrom IN FRAME Main-frame
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       iPlateFrom:HIDDEN IN FRAME Main-frame           = TRUE.

/* SETTINGS FOR FILL-IN iPlateTo IN FRAME Main-frame
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       iPlateTo:HIDDEN IN FRAME Main-frame           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-frame Main-frame
ON WINDOW-CLOSE OF FRAME Main-frame /* <Motor plate numbers > */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BTN_Create
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BTN_Create Main-frame
ON CHOOSE OF BTN_Create IN FRAME Main-frame /* Create DB */
DO:
  IF SEARCH(LC_FILENAME) <> ? THEN DO:
     MESSAGE "File Was Previously Extracted" skip(1)
             "Would You Like To Use It?"
             VIEW-AS ALERT-BOX Question BUTTONS YES-NO
             TITLE "CHOOSE" UPDATE CHOICE AS LOGICAL.
             
  END. 
  IF CHOICE THEN DO:
     RUN FILL-TEMPTABLE.
  END.
  SESSION:SET-WAIT-STATE("GENERAL").
  IF NOT CHOICE THEN DO: 
     RUN createDB.
     RUN DUMP-T-MOTOR. 
  END.   
  SESSION:SET-WAIT-STATE("").
  DISABLE BTN_Create WITH FRAME MAIN-FRAME.
  ENABLE  BTN_OK     WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Main-frame
ON CHOOSE OF Btn_OK IN FRAME Main-frame /* OK */
DO:
  SESSION:SET-WAIT-STATE("GENERAL").
  RUN MainLogic.
  SESSION:SET-WAIT-STATE("").
  APPLY "ENTRY" TO cPlate.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cPlate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cPlate Main-frame
ON LEAVE OF cPlate IN FRAME Main-frame /* Zone Codes */
DO:
  Assign {&self-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME iPlateFrom
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL iPlateFrom Main-frame
ON LEAVE OF iPlateFrom IN FRAME Main-frame /* From PlateNo */
DO:
    Assign {&self-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME iPlateTo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL iPlateTo Main-frame
ON LEAVE OF iPlateTo IN FRAME Main-frame /* To PlateNo */
DO:
    Assign {&self-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-frame 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
  RUN INITIALISE_TABLE. 
  RUN enable_UI.
  LC_FILENAME = "C:\IMS\T-MOTOR.TXT".
  WAIT-FOR CHOOSE OF BTN_Cancel.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AnalyzePlate Main-frame 
PROCEDURE AnalyzePlate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER xPlateNo AS CHAR NO-UNDO.
DEF VAR i AS INT NO-UNDO.
DEF VAR n AS INT NO-UNDO.
DEF VAR cRes AS CHAR NO-UNDO.
DEF VAR c1 AS CHAR NO-UNDO.
DEF VAR cAlpha AS CHAR NO-UNDO.

DO:
    ASSIGN n = LENGTH(TRIM(xPlateNo))
           lError = NO
           cRes = ""
           cAlpha = "".
    DO i = 1 TO n:
       c1 = SUBSTR(xPlateNo, i, 1).
       IF c1 >= "0" AND c1 <= "9" THEN DO:
          cRes = cRes + c1.
       END.
       ELSE DO:
          IF c1 >= "A" AND c1 <= "Z" AND c1 <> "L" THEN DO:
             IF cAlpha = "" THEN DO:
                cAlpha = c1.
             END.
             ELSE DO:
                lError = YES.
             END.
          END.
       END.
    END.
    ASSIGN iPlate = DECIMAL(cRes)
           zPlate = cAlpha.
    IF lError THEN RETURN "ERROR".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateDB Main-frame 
PROCEDURE CreateDB :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
DEFINE BUFFER B-POLCOM FOR POLCOM.
DEFINE BUFFER B-PERSON FOR PERSONS.
DEF VAR cAgt AS CHAR.
FOR EACH smamvi /* where LOOKUP(SMAMVI.VehUsage, {&MOTOR-PRIVATE}) > 0*/ NO-LOCK,
    EACH polcom WHERE polcom.pol_serno = smamvi.pol_serno
                  AND POLCOM.Rec_Type = "1" 
                  AND POLCOM.Expiry >= TODAY
                  AND INDEX("IAS", POLCOM.Status_Code) > 0  
                  AND lookup(POLCOM.PRODUCT,{&MOTOR-OB}) > 0 NO-LOCK,
    EACH B-PERSON OF POLCOM NO-LOCK:
                  
    FIND T-MOTOR WHERE T-MOTOR.Product = POLCOM.Product
                   AND T-MOTOR.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
    IF AVAILABLE T-MOTOR THEN NEXT.
    FIND FIRST B-POLCOM WHERE B-POLCOM.PIN = POLCOM.PIN
                          AND B-POLCOM.PRODUCT = {&MOTOR-OB} 
                        NO-LOCK NO-ERROR.
    IF AVAILABLE B-POLCOM THEN NEXT.                    
    RUN AnalyzePlate (SMAMVI.PlateNo).
    FIND AGENTS WHERE AGENT.AGT_CODE = POLCOM.AGT_CODE NO-LOCK NO-ERROR.
    IF AVAIL AGENTS THEN DO:
       FIND PERSONS WHERE PERSONS.PIN = AGENTS.PIN NO-LOCK NO-ERROR.
       cAgt = POLCOM.AGT_CODE + "-" + PERSONS.FIRSTNAME + " " + PERSONS.Family.
    END.   
    ELSE
       cAgt = POLCOM.AGT_CODE.
          
    CREATE T-MOTOR.
    BUFFER-COPY POLCOM TO T-MOTOR.
    ASSIGN T-MOTOR.BrandName = SMAMVI.BrandName
           T-MOTOR.PlateNo   = SMAMVI.PlateNo
           T-MOTOR.YearMade  = SMAMVI.YearMade
           T-MOTOR.iPlate    = iPlate
           T-MOTOR.zPlate    = zPlate
           T-MOTOR.lBad      = lError
           T-MOTOR.lPrint    = NO
           T-MOTOR.Agency    = STRING(POLCOM.AgencyNo,"999")
           T-MOTOR.AGENT     = cAgt
           iNbrAll = iNbrAll + 1
           iNbrAll:screen-value = STRING(iNbrAll,">>>,>>>,>>9").

    IF zPlate = "" THEN DO:
       FIND FIRST T-MEC WHERE T-MEC.NTO   >= INTEGER(iPlate) 
                          AND T-MEC.NFROM <= INTEGER(iPlate)
                          AND T-MEC.CCODE  = "" NO-LOCK NO-ERROR.
    END.
    ELSE DO:
       FIND FIRST T-MEC WHERE T-MEC.NTO   >= INTEGER(iPlate) 
                          AND T-MEC.NFROM <= INTEGER(iPlate) 
                          AND INDEX(T-MEC.CCODE,zPlate) > 0 NO-LOCK NO-ERROR.
       IF NOT AVAIL T-MEC THEN                    
          FIND FIRST T-MEC WHERE T-MEC.NTO   >= INTEGER(iPlate) 
                             AND T-MEC.NFROM <= INTEGER(iPlate) 
                             AND T-MEC.CCODE = "OTHERS" NO-LOCK NO-ERROR.
    END.

    IF AVAIL T-MEC THEN
       ASSIGN T-MOTOR.Month = T-MEC.CMonth.
    ELSE   
       ASSIGN T-MOTOR.Month = "N/A".
              
    IF POLCOM.Adr_Seq > 0 THEN DO:
       FIND ADDRESS WHERE ADDRESS.PIN = POLCOM.PIN 
                      AND ADDRESS.Adr_Seq = POLCOM.Adr_Seq NO-LOCK NO-ERROR.
       IF NOT AVAILABLE ADDRESS THEN DO:
          FIND FIRST ADDRESS WHERE ADDRESS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.           
       END.
    END.
    ELSE DO:
       FIND FIRST ADDRESS WHERE ADDRESS.PIN = B-PERSON.PIN AND ADDRESS.ADR_SEQ = B-PERSON.Col_Adr NO-LOCK NO-ERROR.
       IF NOT AVAIL ADDRESS THEN 
          FIND FIRST ADDRESS WHERE ADDRESS.PIN = B-PERSON.PIN NO-LOCK NO-ERROR.
    END.
    IF B-PERSON.Mobile <> "" THEN DO:
       T-MOTOR.PhoneNos = B-PERSON.Mobile + " ".
    END.   
    IF AVAILABLE ADDRESS THEN DO:
       DO j = 1 TO 3:
          IF ADDRESS.Adr_Phone[j] <> ""
             THEN T-MOTOR.PhoneNos = T-MOTOR.PhoneNos + " " + ADDRESS.Adr_Phone[j].
       END.
       T-MOTOR.PhoneNos = TRIM(T-MOTOR.PhoneNos).
    END.
    T-MOTOR.cAddress = ADDRESS.Adr_Line1 + " " + ADDRESS.Adr_Line2 + " " +  ADDRESS.Adr_Line3.
    DISPLAY iNbrAll WITH FRAME main-frame.
   /* IF iNbrAll > 300 THEN RETURN "".*/
END.
END.
return "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateDb1 Main-frame 
PROCEDURE CreateDb1 :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
DEFINE BUFFER B-POLCOM FOR POLCOM.
DEFINE BUFFER B-PERSON FOR PERSONS.
DEF VAR cAgt AS CHAR.
FOR EACH smamvi where LOOKUP(SMAMVI.VehUsage, {&MOTOR-PRIVATE}) > 0 NO-LOCK,
    EACH polcom WHERE polcom.pol_serno = smamvi.pol_serno
                  AND POLCOM.Rec_Type = "1" 
                  AND POLCOM.Expiry >= TODAY
                  AND INDEX("IAS", POLCOM.Status_Code) > 0  
                  AND POLCOM.PRODUCT <> {&MOTOR-OB} NO-LOCK,
    EACH B-PERSON OF POLCOM NO-LOCK:
                  
    FIND T-MOTOR WHERE T-MOTOR.Product = POLCOM.Product
                   AND T-MOTOR.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
    IF AVAILABLE T-MOTOR THEN NEXT.
    FIND FIRST B-POLCOM WHERE B-POLCOM.PIN = POLCOM.PIN
                          AND B-POLCOM.PRODUCT = {&MOTOR-OB} 
                        NO-LOCK NO-ERROR.
    IF AVAILABLE B-POLCOM THEN NEXT.                    
    RUN AnalyzePlate (SMAMVI.PlateNo).
    FIND AGENTS WHERE AGENT.AGT_CODE = POLCOM.AGT_CODE NO-LOCK NO-ERROR.
    IF AVAIL AGENTS THEN DO:
       FIND PERSONS WHERE PERSONS.PIN = AGENTS.PIN NO-LOCK NO-ERROR.
       cAgt = POLCOM.AGT_CODE + "-" + PERSONS.FIRSTNAME + " " + PERSONS.Family.
    END.   
    ELSE
       cAgt = POLCOM.AGT_CODE.
          
    CREATE T-MOTOR.
    BUFFER-COPY POLCOM TO T-MOTOR.
    ASSIGN T-MOTOR.BrandName = SMAMVI.BrandName
           T-MOTOR.PlateNo   = SMAMVI.PlateNo
           T-MOTOR.YearMade  = SMAMVI.YearMade
           T-MOTOR.iPlate    = iPlate
           T-MOTOR.zPlate    = zPlate
           T-MOTOR.lBad      = lError
           T-MOTOR.lPrint    = NO
           T-MOTOR.Agency    = STRING(POLCOM.AgencyNo,"999")
           T-MOTOR.AGENT     = cAgt
           iNbrAll = iNbrAll + 1
           iNbrAll:screen-value = STRING(iNbrAll,">>>,>>>,>>9").

    IF zPlate = "" THEN DO:
       FIND FIRST T-MEC WHERE T-MEC.NTO   >= INTEGER(iPlate) 
                          AND T-MEC.NFROM <= INTEGER(iPlate)
                          AND T-MEC.CCODE  = "" NO-LOCK NO-ERROR.
    END.
    ELSE DO:
       FIND FIRST T-MEC WHERE T-MEC.NTO   >= INTEGER(iPlate) 
                          AND T-MEC.NFROM <= INTEGER(iPlate) 
                          AND INDEX(T-MEC.CCODE,zPlate) > 0 NO-LOCK NO-ERROR.
       IF NOT AVAIL T-MEC THEN                    
          FIND FIRST T-MEC WHERE T-MEC.NTO   >= INTEGER(iPlate) 
                             AND T-MEC.NFROM <= INTEGER(iPlate) 
                             AND T-MEC.CCODE = "OTHERS" NO-LOCK NO-ERROR.
    END.

    IF AVAIL T-MEC THEN
       ASSIGN T-MOTOR.Month = T-MEC.CMonth.
    ELSE   
       ASSIGN T-MOTOR.Month = "N/A".
              
    IF POLCOM.Adr_Seq > 0 THEN DO:
       FIND ADDRESS WHERE ADDRESS.PIN = POLCOM.PIN 
                      AND ADDRESS.Adr_Seq = POLCOM.Adr_Seq NO-LOCK NO-ERROR.
       IF NOT AVAILABLE ADDRESS THEN DO:
          FIND FIRST ADDRESS WHERE ADDRESS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.           
       END.
    END.
    ELSE DO:
       FIND FIRST ADDRESS WHERE ADDRESS.PIN = B-PERSON.PIN AND ADDRESS.ADR_SEQ = B-PERSON.Col_Adr NO-LOCK NO-ERROR.
       IF NOT AVAIL ADDRESS THEN 
          FIND FIRST ADDRESS WHERE ADDRESS.PIN = B-PERSON.PIN NO-LOCK NO-ERROR.
    END.
    IF B-PERSON.Mobile <> "" THEN DO:
       T-MOTOR.PhoneNos = B-PERSON.Mobile + " ".
    END.   
    IF AVAILABLE ADDRESS THEN DO:
       DO j = 1 TO 3:
          IF ADDRESS.Adr_Phone[j] <> ""
             THEN T-MOTOR.PhoneNos = T-MOTOR.PhoneNos + " " + ADDRESS.Adr_Phone[j].
       END.
       T-MOTOR.PhoneNos = TRIM(T-MOTOR.PhoneNos).
    END.
    T-MOTOR.cAddress = ADDRESS.Adr_Line1 + " " + ADDRESS.Adr_Line2 + " " +  ADDRESS.Adr_Line3.
    DISPLAY iNbrAll WITH FRAME main-frame.
   /* IF iNbrAll > 300 THEN RETURN "".*/
END.
END.
return "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-frame  _DEFAULT-DISABLE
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
  HIDE FRAME Main-frame.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DUMP-T-MOTOR Main-frame 
PROCEDURE DUMP-T-MOTOR :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
OUTPUT TO VALUE(LC_FILENAME).
FOR EACH T-MOTOR NO-LOCK:
    EXPORT T-MOTOR.
END.
OUTPUT CLOSE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-frame  _DEFAULT-ENABLE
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
  DISPLAY MONTHS_LIST iNbrAll iNbr iTotNbr 
      WITH FRAME Main-frame.
  ENABLE BTN_Create MONTHS_LIST Btn_Cancel iNbrAll iNbr iTotNbr RECT-1 
      WITH FRAME Main-frame.
  VIEW FRAME Main-frame.
  {&OPEN-BROWSERS-IN-QUERY-Main-frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Fill-TempTable Main-frame 
PROCEDURE Fill-TempTable :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
INPUT FROM VALUE(LC_FILENAME). 
REPEAT:
    iNbrAll = iNbrAll + 1.
    iNbrAll:screen-value = STRING(iNbrAll,">>>,>>>,>>9").
    CREATE T-MOTOR.
    IMPORT T-MOTOR.
END.
INPUT CLOSE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE INITIALISE_TABLE Main-frame 
PROCEDURE INITIALISE_TABLE :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
cMthList = "".

FOR EACH CODES WHERE CODES.TBL_NAME = "MECHANIC" AND CODES.CODE BEGINS STRING(YEAR(TODAY),"9999") NO-LOCK:
    CREATE T-MEC.
    ASSIGN NFROM  = INTEGER(CODES.ENG_FULL)
           NTO    = INTEGER(CODES.ENG_SHORT)
           CCODE  = CODES.FRN_FULL
           CMONTH = CODES.FRN_SHORT.
   IF LOOKUP(TRIM(CODES.FRN_SHORT),cMthList) = 0 THEN cMthList = cMthList + "," + CODES.FRN_SHORT.
END.    
cMthList = SUBSTR(cMthList,2).

DO WITH FRAME Main-frame:
   MONTHS_LIST:LIST-ITEMS = cMthList .
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE MainLogic Main-frame 
PROCEDURE MainLogic :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
/*cPlate = TRIM(cPlate).
IF cPlate = "" AND iPlateFrom = 0 AND iPlateTo = 0 THEN LEAVE.*/
ASSIGN iNbr = 0.

FOR EACH T-MOTOR WHERE T-MOTOR.Month = MONTHS_LIST:SCREEN-VALUE /*>= iPlateFrom
                   AND T-MOTOR.iPlate <= iPlateTo */ NO-LOCK:
/*    IF trim(cPlate) <> "" THEN DO:
       IF index(cPlate, T-MOTOR.zPlate) = 0 THEN NEXT.
    END.
    ELSE DO:
       IF T-MOTOR.zPlate <> "" THEN NEXT.
    END.*/
    
    ASSIGN T-MOTOR.lPrint = YES
           iNbr = iNbr + 1
           iTotNbr = iTotNbr + 1
           iNbr:screen-value = STRING(iNbr,">>>,>>>,>>9")
           iTOTNbr:screen-value = STRING(iTOTNbr,">>>,>>>,>>9").
           
    /*DISPLAY T-MOTOR.iPlate
            T-MOTOR.zPlate
            T-MOTOR.PlateNo
            T-MOTOR.product 
            T-MOTOR.policy_no 
            T-MOTOR.expiry
            WITH FRAME xxx DOWN STREAM-IO WIDTH 200.
    PAUSE 0.*/
END.

IF iTotNbr > 0 THEN DO:
   OUTPUT TO c:\ims\BI-Motors.txt.
   EXPORT "Agency" "Agent" "Product"
          "Policy_no" "Serial#" "Policy Holder" "Inception" 
          "Expiry" "Status" "BrandName" "Plate No" "Year" 
          "Plate#" "Zone" "Bad?" "Print?" "Phone nos" "Month"
       .
  FOR EACH T-MOTOR WHERE T-MOTOR.lPrint = YES NO-LOCK:
       EXPORT T-MOTOR.
   END.
   OUTPUT CLOSE.    
   MESSAGE iTotNbr "Policies were Exported to: c:\ims\BI-Motors.txt" SKIP(1)
       VIEW-AS ALERT-BOX INFORMATION.
END.
END.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

