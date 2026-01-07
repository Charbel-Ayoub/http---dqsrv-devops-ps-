&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v9r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Win

/* Temp-Table and Buffer definitions                                    */
DEFINE SHARED TEMP-TABLE T-QUOTATION NO-UNDO LIKE QUOTATION
       FIELD T-Desc AS CHAR.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Win 
/*------------------------------------------------------------------------
 File       : DetailsOfVehicle .w
 Description:                                                           */

/* ***************************  Definitions  ************************** */

{incl\sysvar.i}
{incl\GetProg.i}

/* PARAMETERS DEFINITIONS:   */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    DEF INPUT PARAM PI_ClmSerNo     AS INT  NO-UNDO.
    DEF INPUT PARAM PI_VehNo        AS INT  NO-UNDO.
    DEF INPUT PARAM PC_Type         AS CHAR NO-UNDO.
    DEF INPUT PARAM PC_Action       AS CHAR NO-UNDO.
    DEF OUTPUT PARAM Pc_Return      AS CHAR NO-UNDO.
&ELSE
    DEF VAR PI_ClmSerNo  AS INT   NO-UNDO.
    DEF VAR PI_VehNo     AS INT   NO-UNDO.
    DEF VAR PC_Type      AS CHAR  NO-UNDO.
    DEF VAR PC_Action    AS CHAR  NO-UNDO.
    DEF VAR pc_Return    AS CHAR  NO-UNDO.
    ASSIGN PI_ClmSerNo = 323857 
           PI_VehNo    = 1
           PC_Type     = "V"
           PC_Action   = "View".
&ENDIF

/**/
/*DEF TEMP-TABLE T-OldValues LIKE T-Quotation.*/
DEF VAR LC_StatusList AS CHAR NO-UNDO.
DEF VAR LC_DescList   AS CHAR NO-UNDO.

/* VARIABLES DEFINITIONS    */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Win
&Scoped-define BROWSE-NAME Quot-Brw

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-Quotation

/* Definitions for BROWSE Quot-Brw                                      */
&Scoped-define FIELDS-IN-QUERY-Quot-Brw T-Quotation.Pin T-Quotation.T-Desc T-Quotation.LaborCost T-Quotation.LaborDiscPct T-Quotation.LaborDiscount T-Quotation.PartsCost T-Quotation.PartsDiscPct T-Quotation.PartsDiscount T-Quotation.LaborAndParts T-Quotation.Miscellaneous   
&Scoped-define ENABLED-FIELDS-IN-QUERY-Quot-Brw   
&Scoped-define SELF-NAME Quot-Brw
&Scoped-define QUERY-STRING-Quot-Brw FOR EACH T-Quotation WHERE T-Quotation.ClaimSerno    = PI_ClmSerNo                            AND T-Quotation.VehNo         = PI_VehNo                            AND (T-Quotation.Status_Code  = "A" OR T-Quotation.Status_Code = "R")
&Scoped-define OPEN-QUERY-Quot-Brw OPEN QUERY {&SELF-NAME}     FOR EACH T-Quotation WHERE T-Quotation.ClaimSerno    = PI_ClmSerNo                            AND T-Quotation.VehNo         = PI_VehNo                            AND (T-Quotation.Status_Code  = "A" OR T-Quotation.Status_Code = "R").
&Scoped-define TABLES-IN-QUERY-Quot-Brw T-Quotation
&Scoped-define FIRST-TABLE-IN-QUERY-Quot-Brw T-Quotation


/* Definitions for DIALOG-BOX Main-Win                                  */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Main-Win ~
    ~{&OPEN-QUERY-Quot-Brw}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Cancel Quot-Brw B_OK 
&Scoped-Define DISPLAYED-OBJECTS LC_Garage 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Cancel AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/close_u.bmp":U
     IMAGE-DOWN FILE "icons/close_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/close_h.bmp":U
     LABEL "Cancel":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Cancel Search and Return"
     BGCOLOR 8 .

DEFINE BUTTON B_OK AUTO-END-KEY DEFAULT 
     LABEL "Create Evaluation":L 
     SIZE 19.4 BY 1.14
     BGCOLOR 8 FONT 4.

DEFINE VARIABLE LC_Garage AS CHARACTER FORMAT "X(60)":U 
     LABEL "Garage" 
     VIEW-AS FILL-IN 
     SIZE 58.8 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-168
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 142.4 BY 1.67.

DEFINE RECTANGLE RECT-172
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 142.4 BY 7.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY Quot-Brw FOR 
      T-Quotation SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE Quot-Brw
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS Quot-Brw Main-Win _FREEFORM
  QUERY Quot-Brw DISPLAY
      T-Quotation.Pin         COLUMN-LABEL "Supplier!PIN"    FORMAT ">>>>>>>>"    
T-Quotation.T-Desc          COLUMN-LABEL "Status Code"     FORMAT "X(13)" 
T-Quotation.LaborCost       COLUMN-LABEL "Labor!Cost"      FORMAT ">>>,>>>,>>>,>>9.99<" LABEL-BGCOLOR 12 LABEL-FGCOLOR 15 COLUMN-FONT 8
T-Quotation.LaborDiscPct    COLUMN-LABEL "Labor!DiscPct"   FORMAT ">>9.99"              LABEL-BGCOLOR 12 LABEL-FGCOLOR 15 COLUMN-FONT 8
T-Quotation.LaborDiscount   COLUMN-LABEL "Labor!Discount"  FORMAT ">>>,>>9.99<"         LABEL-BGCOLOR 12 LABEL-FGCOLOR 15 COLUMN-FONT 8
T-Quotation.PartsCost       COLUMN-LABEL "Parts!Cost"      FORMAT ">>>,>>>,>>>,>>9.99<" LABEL-BGCOLOR 9  LABEL-FGCOLOR 15 COLUMN-FONT 8
T-Quotation.PartsDiscPct    COLUMN-LABEL "Parts!DiscPct"   FORMAT ">>9.99"              LABEL-BGCOLOR 9  LABEL-FGCOLOR 15 COLUMN-FONT 8
T-Quotation.PartsDiscount   COLUMN-LABEL "Parts!Discount"  FORMAT ">>>,>>9.99<"         LABEL-BGCOLOR 9  LABEL-FGCOLOR 15 COLUMN-FONT 8
T-Quotation.LaborAndParts   COLUMN-LABEL "Labor &!Parts"   FORMAT ">>>,>>>,>>9.99<"     COLUMN-FONT 8
T-Quotation.Miscellaneous   COLUMN-LABEL "Miscellaneous"   FORMAT ">>>,>>>,>>9.99<"     COLUMN-FONT 8
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 138.6 BY 5
         FONT 4 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Win
     B_Cancel AT ROW 1.43 COL 137
     Quot-Brw AT ROW 3.19 COL 3
     B_OK AT ROW 8.38 COL 122.2 HELP
          "Return Selected Item(s)"
     LC_Garage AT ROW 8.48 COL 10.6 COLON-ALIGNED
     RECT-172 AT ROW 2.81 COL 1.4
     RECT-168 AT ROW 1.24 COL 1.4
     "QUOTATIONS" VIEW-AS TEXT
          SIZE 21.8 BY .95 AT ROW 1.52 COL 61.8
          FGCOLOR 1 FONT 23
     SPACE(61.19) SKIP(7.62)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Help on Quotation".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Dialog-Box
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: T-QUOTATION T "SHARED" NO-UNDO ims QUOTATION
      ADDITIONAL-FIELDS:
          FIELD T-Desc AS CHAR
      END-FIELDS.
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Win
                                                                        */
/* BROWSE-TAB Quot-Brw B_Cancel Main-Win */
ASSIGN 
       FRAME Main-Win:SCROLLABLE       = FALSE
       FRAME Main-Win:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN LC_Garage IN FRAME Main-Win
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-168 IN FRAME Main-Win
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-172 IN FRAME Main-Win
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE Quot-Brw
/* Query rebuild information for BROWSE Quot-Brw
     _START_FREEFORM
OPEN QUERY {&SELF-NAME}
    FOR EACH T-Quotation WHERE T-Quotation.ClaimSerno    = PI_ClmSerNo
                           AND T-Quotation.VehNo         = PI_VehNo
                           AND (T-Quotation.Status_Code  = "A" OR T-Quotation.Status_Code = "R").
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE Quot-Brw */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Win Main-Win
ON END-ERROR OF FRAME Main-Win /* Help on Quotation */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Win Main-Win
ON GO OF FRAME Main-Win /* Help on Quotation */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Win Main-Win
ON WINDOW-CLOSE OF FRAME Main-Win /* Help on Quotation */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel Main-Win
ON CHOOSE OF B_Cancel IN FRAME Main-Win /* Cancel */
DO:
  APPLY "CLOSE" TO THIS-PROCEDURE.
  /*IF PC_Action = "View" THEN RETURN "". 
  Pc_Return  = "Cancel".
  FOR EACH T-Quotation :
      DELETE T-Quotation.
  END.

  FOR EACH T-OldValues :
      CREATE T-Quotation.
      BUFFER-COPY T-OldValues TO T-Quotation.
      DELETE T-OldValues.
  END. */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK Main-Win
ON CHOOSE OF B_OK IN FRAME Main-Win /* Create Evaluation */
DO:
  /*IF PC_Action = "View" THEN RETURN "". 

  FIND CURRENT T-Quotation NO-ERROR.
  IF NOT AVAIL T-Quotation THEN RETURN "Error".

  ASSIGN T-Quotation.Status_Code  = T-Quotation.Status_Code:SCREEN-VALUE IN BROWSE Quot-Brw
         T-Quotation.DateReceived = DATE(T-Quotation.DateReceived:SCREEN-VALUE IN BROWSE Quot-Brw).

  IF T-Quotation.Status_Code  = "A" AND  T-Quotation.DateReceived  = ? THEN
       ASSIGN T-Quotation.DateReceived  = TODAY.

  RUN ValidateData.
  IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
  
  FOR EACH T-OldValues :
      DELETE T-OldValues.
  END.  */
  ASSIGN PC_Return = "CreateEval" .
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME Quot-Brw
&Scoped-define SELF-NAME Quot-Brw
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Quot-Brw Main-Win
ON ENTRY OF Quot-Brw IN FRAME Main-Win
DO:
    {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Quot-Brw Main-Win
ON VALUE-CHANGED OF Quot-Brw IN FRAME Main-Win
DO:
  IF NOT AVAIL T-Quotation THEN RETURN "Error".
  FIND Persons WHERE Persons.Pin = T-Quotation.Pin NO-LOCK NO-ERROR.
  IF NOT AVAIL Persons THEN RETURN "Error".
  ASSIGN LC_Garage:SCREEN-VALUE = Persons.FirstName + " " + Persons.Father + " " + Persons.Family
         LC_Garage.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Win 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.
/*ON "Leave" OF T-Quotation.Status_Code
DO:
    RUN CheckStatus.
END.
ON "Leave" OF T-Quotation.DateReceived
DO:
    RUN CheckDate.
END.
ON "MOUSE-SELECT-DBLCLICK" OF T-Quotation.Status_Code
DO:
    RUN ChgStatus.
END.   */
/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
  RUN BeforeEnable.
  IF RETURN-VALUE <> "" THEN RETURN "Error".
  RUN enable_UI.
  RUN SetFrame.
  WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE BeforeEnable Main-Win 
PROCEDURE BeforeEnable :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FIND FIRST T-Quotation WHERE T-Quotation.ClaimSerno = PI_ClmSerNo  
                         AND T-Quotation.VehNo      = PI_VehNo 
                         AND LOOKUP(T-Quotation.Status_Code,"A,R") > 0 NO-LOCK NO-ERROR.
IF NOT AVAIL T-Quotation THEN DO:
    MESSAGE "All the Quotations are either Cancelled, Sent or Pending!" SKIP
            "Please update them and retry !"
        VIEW-AS ALERT-BOX INFORMATION.
    RETURN "Error".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckDate Main-Win 
PROCEDURE CheckDate :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
/*DO WITH FRAME Main-Win:
    IF NOT AVAIL T-Quotation THEN RETURN "Error".

    ASSIGN T-Quotation.DateReceived = DATE(T-Quotation.DateReceived:SCREEN-VALUE IN BROWSE Quot-Brw).

    IF T-Quotation.DateReceived < T-Quotation.DateSent THEN DO:
        MESSAGE "Date Error!"
            VIEW-AS ALERT-BOX ERROR.
        ASSIGN T-Quotation.DateReceived = ?
               T-Quotation.DateReceived:SCREEN-VALUE IN BROWSE Quot-Brw = "". 
    END.
END.  */
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckStatus Main-Win 
PROCEDURE CheckStatus :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
/*DO WITH FRAME Main-Win:
    IF NOT AVAIL T-Quotation THEN RETURN "Error".

    ASSIGN T-Quotation.Status_Code:SCREEN-VALUE IN BROWSE Quot-Brw = CAPS(T-Quotation.Status_Code:SCREEN-VALUE IN BROWSE Quot-Brw)  
           T-Quotation.Status_Code  = T-Quotation.Status_Code:SCREEN-VALUE IN BROWSE Quot-Brw
           T-Quotation.DateReceived = DATE(T-Quotation.DateReceived:SCREEN-VALUE IN BROWSE Quot-Brw).

    IF LOOKUP(T-Quotation.Status_Code,"A,R") = 0  THEN DO:
        MESSAGE "The status code should either be (A)cccepted or (R)ejected!"
                "Please correct it."
            VIEW-AS ALERT-BOX ERROR.
        ASSIGN T-Quotation.Status_Code = "R"
               T-Quotation.Status_Code:SCREEN-VALUE IN BROWSE Quot-Brw = "R".  
    END.
    IF T-Quotation.Status_Code = "A" AND T-Quotation.DateReceived = ? THEN DO:
        ASSIGN T-Quotation.DateReceived = TODAY
               T-Quotation.DateReceived:SCREEN-VALUE IN BROWSE Quot-Brw = STRING(T-Quotation.DateReceived). 
    END.
END.  */
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ChgStatus Main-Win 
PROCEDURE ChgStatus :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
/*DO WITH FRAME Main-Win:
    IF NOT AVAIL T-Quotation THEN RETURN "Error".
    
    ASSIGN T-Quotation.Status_Code  = T-Quotation.Status_Code:SCREEN-VALUE IN BROWSE Quot-Brw.
    IF T-Quotation.STATUS_Code = "R" THEN
        ASSIGN T-Quotation.STATUS_Code:SCREEN-VALUE IN BROWSE Quot-Brw = "A"
               T-Quotation.STATUS_Code = "A" .
    ELSE ASSIGN T-Quotation.STATUS_Code:SCREEN-VALUE IN BROWSE Quot-Brw = "R"
               T-Quotation.STATUS_Code = "R" .
    RUN CheckStatus.

END. */
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-Win  _DEFAULT-DISABLE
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
  HIDE FRAME Main-Win.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-Win  _DEFAULT-ENABLE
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
  DISPLAY LC_Garage 
      WITH FRAME Main-Win.
  ENABLE B_Cancel Quot-Brw B_OK 
      WITH FRAME Main-Win.
  VIEW FRAME Main-Win.
  {&OPEN-BROWSERS-IN-QUERY-Main-Win}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuotQuery Main-Win 
PROCEDURE OpenQuotQuery :
DO WITH FRAME Main-Win:
    OPEN QUERY Quot-Brw
        FOR EACH T-Quotation WHERE T-Quotation.ClaimSerno    = PI_ClmSerNo
                               AND T-Quotation.VehNo         = PI_VehNo
                               AND (T-Quotation.Status_Code  = "A" OR T-Quotation.Status_Code = "R").
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame Main-Win 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Win:
    ASSIGN LC_StatusList = "P,S,A,R,C"
           LC_DescList   = "Pending,Sent,Accepted,Rejected,Cancelled".

    FIND FIRST T-Quotation WHERE T-Quotation.ClaimSerno = PI_ClmSerNo  
                             AND T-Quotation.VehNo      = PI_VehNo NO-LOCK NO-ERROR.
    IF NOT AVAIL T-Quotation THEN RETURN "Error".

    FOR EACH T-Quotation WHERE T-Quotation.ClaimSerNo = PI_ClmSerNo :
        ASSIGN T-Quotation.T-Desc  = ENTRY(LOOKUP(T-Quotation.Status_Code,LC_StatusList),LC_DescList) .
    END.
    
    IF PC_Action = "View" THEN B_OK:SENSITIVE = FALSE.
    RUN OpenQuotQuery.
    APPLY "VALUE-CHANGED" TO Quot-Brw.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateData Main-Win 
PROCEDURE ValidateData :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
/*DO WITH FRAME Main-Win:
  DEF VAR Li_Count  AS INT NO-UNDO.
  FOR EACH T-Quotation WHERE T-Quotation.ClaimSerNo  = PI_ClmSerNo 
                         AND T-Quotation.VehNo       = PI_VehNo 
                         AND T-Quotation.Status_Code = "A" NO-LOCK:
      ASSIGN Li_Count = Li_Count + 1.
  END.  
  IF Li_Count = 2 THEN DO:
      FIND FIRST T-Quotation WHERE T-Quotation.ClaimSerNo  = PI_ClmSerNo 
                               AND T-Quotation.VehNo       = PI_VehNo
                               AND T-Quotation.Status_Code = "A" 
                               AND T-Quotation.QType       = "3" NO-LOCK NO-ERROR.
      IF AVAIL T-Quotation THEN DO:
          MESSAGE "You can't save the records!" SKIP
                  "The Status Codes are wrong."
              VIEW-AS ALERT-BOX ERROR.
          RETURN "Error".
      END.
      FIND T-Quotation  WHERE T-Quotation.ClaimSerNo  = PI_ClmSerNo 
                          AND T-Quotation.VehNo       = PI_VehNo
                          AND T-Quotation.Status_Code = "A" 
                          AND T-Quotation.QType       = "1" NO-LOCK NO-ERROR.
      IF NOT AVAIL T-Quotation THEN DO:
          MESSAGE "You can't save the records!" SKIP
                  "The Status Codes are wrong."
              VIEW-AS ALERT-BOX ERROR.
          RETURN "Error".
      END.
      FIND T-Quotation  WHERE T-Quotation.ClaimSerNo  = PI_ClmSerNo 
                          AND T-Quotation.VehNo       = PI_VehNo
                          AND T-Quotation.Status_Code = "A" 
                          AND T-Quotation.QType       = "2" NO-LOCK NO-ERROR.
      IF NOT AVAIL T-Quotation THEN DO:
          MESSAGE "You can't save the records!" SKIP
                  "The Status Codes are wrong."
              VIEW-AS ALERT-BOX ERROR.
          RETURN "Error".
      END.
  END.
  IF Li_Count > 2 THEN DO:
      MESSAGE "You can't save the records!" SKIP
              "The Status Codes are wrong."
          VIEW-AS ALERT-BOX ERROR.
      RETURN "Error".
  END.
END. */
RETURN "".   
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

