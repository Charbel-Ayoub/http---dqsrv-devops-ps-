&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-UNPAID FOR UNPAID.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
         File: util\R-AccL.w
  Description: System Users List
       Author: B. Kassab
 XLS Password: SysAdmin
------------------------------------------------------------------------*/

{incl\sysvar.i}

&SCOPED-DEFINE MENU_RUN     no
&SCOPED-DEFINE PATH_NAME    "insur\reports\sna\"

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT  PARAMETER PI_PolSerNo AS INT  NO-UNDO.
DEF INPUT  PARAMETER PI_SubSerNo AS INT  NO-UNDO.
&ELSE
{incl\UIBisRun.i}

DEF VAR PI_SubSerNo AS INT               NO-UNDO.
DEF var PI_PolSerNo AS INT  NO-UNDO.
ASSIGN PI_SubSerNo = 342603.
Assign PI_PolSerno = 10280.
&ENDIF



/* ************************ DEFINE REPORT HERE  *********************** */


DEF VAR LL_Halted           AS LOG          NO-UNDO.
DEF VAR PB_NRecords         AS INT          NO-UNDO.
DEF VAR PB_Total            AS INT          NO-UNDO.
DEF VAR LC_Work             AS CHAR         NO-UNDO.
DEF VAR LI_Work             AS INT          NO-UNDO.
DEF VAR LL_Work             AS LOG          NO-UNDO.
DEF VAR LC_RETURN           AS CHAR         NO-UNDO.
DEF VAR i                   AS INT          NO-UNDO.
DEF VAR LI_LNG              AS INT  init 1  NO-UNDO.
DEF VAR LD_Date         AS DATE   NO-UNDO.
DEF VAR LR_UnpaidRec    AS RECID  NO-UNDO.

{\dqprog\incl\worddef2.i}

/* Parameters Definitions ---                                           */
&IF "{&REP_SCOPE}" = "R" &THEN          /* IF Printing 1 Record Only */
&IF DEFINED(UIB_is_Running) NE 0 &THEN
DEF VAR LR_RECID AS RECID NO-UNDO.
FIND FIRST USERS NO-LOCK.
ASSIGN LR_RECID = RECID(USERS).
&ELSE
DEF INPUT PARAMETER LR_RECID AS RECID NO-UNDO.
&ENDIF
&ENDIF

/* Local Variable Definitions ---                                       */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES GLDOCDET

/* Definitions for DIALOG-BOX Main-Dlg                                  */
&Scoped-define QUERY-STRING-Main-Dlg FOR EACH GLDOCDET SHARE-LOCK
&Scoped-define OPEN-QUERY-Main-Dlg OPEN QUERY Main-Dlg FOR EACH GLDOCDET SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-Main-Dlg GLDOCDET
&Scoped-define FIRST-TABLE-IN-QUERY-Main-Dlg GLDOCDET


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Rs_Choice Btn_Print Btn_Cancel RECT-1 RECT-2 
&Scoped-Define DISPLAYED-OBJECTS Rs_Choice 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Close" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_Print 
     LABEL "Print" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE F_Dte AS DATE FORMAT "99/99/9999":U 
     LABEL "Request Date" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 17 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE Rs_Choice AS INTEGER INITIAL 3 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Annulation suite à une &demande", 3,
"Annulation avec &Ristourne", 2,
"&Lettre D'échéance", 4,
"&Mise en Demeure", 5,
"&Résiliation", 1
     SIZE 40.8 BY 3.91 TOOLTIP "Word Document"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 44.4 BY 4.86.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 44.4 BY 1.62.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY Main-Dlg FOR 
      GLDOCDET SCROLLING.
&ANALYZE-RESUME

/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     Rs_Choice AT ROW 1.86 COL 4.4 NO-LABEL
     Btn_Print AT ROW 5.91 COL 48.2 HELP
          "Generate Report"
     F_Dte AT ROW 6.95 COL 25.4 COLON-ALIGNED
     Btn_Cancel AT ROW 7.14 COL 48.2
     RECT-1 AT ROW 1.43 COL 1.8
     RECT-2 AT ROW 6.62 COL 1.8
     " Forms" VIEW-AS TEXT
          SIZE 7.4 BY .62 AT ROW 1.14 COL 2.4
     " Additional Info" VIEW-AS TEXT
          SIZE 14.6 BY .62 AT ROW 6.38 COL 2.4
     SPACE(47.19) SKIP(1.42)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Miscellaneous Policy Related Documents Printing"
         DEFAULT-BUTTON Btn_Print CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-UNPAID B "?" ? ims UNPAID
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
                                                                        */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE
       FRAME Main-Dlg:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN F_Dte IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Main-Dlg
/* Query rebuild information for DIALOG-BOX Main-Dlg
     _TblList          = "ims.GLDOCDET"
     _Options          = "SHARE-LOCK"
     _Query            is OPENED
*/  /* DIALOG-BOX Main-Dlg */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Miscellaneous Policy Related Documents Printing */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON ENTRY OF FRAME Main-Dlg /* Miscellaneous Policy Related Documents Printing */
DO:
  APPLY "Value-Changed" TO Rs_Choice.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Miscellaneous Policy Related Documents Printing */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Miscellaneous Policy Related Documents Printing */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Main-Dlg
ON CHOOSE OF Btn_Cancel IN FRAME Main-Dlg /* Close */
DO:
   IF SELF:LABEL = "Stop" THEN DO:
      LL_Halted = yes.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print Main-Dlg
ON CHOOSE OF Btn_Print IN FRAME Main-Dlg /* Print */
DO:
  ASSIGN F_Dte.
  if f_Dte:visible = YES  and DATE(f_Dte:screEn-value) = ? then 
     DO:
       Message "The request date is mandatory" VIEW-AS ALERT-BOX.
       Apply "Entry" TO f_Dte.
     END.  
  ELSE IF f_Dte:visible = YES AND (f_Dte > TODAY OR f_Dte < (TODAY - 365))  then 
     DO:
       Message "The request date should not be greater than today" skip "and not too far. Please..." VIEW-AS ALERT-BOX.
       Apply "Entry" TO f_Dte.
     END.
  ELSE RUN PrintWordDoc.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Rs_Choice
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Rs_Choice Main-Dlg
ON LEAVE OF Rs_Choice IN FRAME Main-Dlg
DO:
  ASSIGN {&SELF-NAME}.
  aSSIGN RS_CHOICE.
    If RS_Choice = 2 OR  Rs_Choice = 3 then do:
        Enable f_Dte with frame Main-dlg.
        Apply "Entry" to f_dte.
    end.    

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Rs_Choice Main-Dlg
ON VALUE-CHANGED OF Rs_Choice IN FRAME Main-Dlg
DO:
    ASSIGN {&SELF-NAME}.
    ASSIGN RS_CHOICE.
    If RS_Choice = 2 OR  Rs_Choice = 3 then do:
        VIEW f_Dte.
        ENABLE f_Dte WITH frame Main-dlg.
        DISPLAY F_DTE WITH frame Main-dlg.  
        Apply "Entry" to f_dte.
    end.  
    Else HIDE f_Dte .
    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN Inititalisation. 
   IF RETURN-VALUE <> "" THEN 
      UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   RUN enable_UI.
   WAIT-FOR CHOOSE OF Btn_Cancel IN FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

{incl\WordProc.i}

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
&IF "{&MENU_RUN}" = "yes" &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
&ENDIF
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-Dlg  _DEFAULT-DISABLE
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
  HIDE FRAME Main-Dlg.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-Dlg  _DEFAULT-ENABLE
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

  {&OPEN-QUERY-Main-Dlg}
  GET FIRST Main-Dlg.
  DISPLAY Rs_Choice 
      WITH FRAME Main-Dlg.
  ENABLE Rs_Choice Btn_Print Btn_Cancel RECT-1 RECT-2 
      WITH FRAME Main-Dlg.
  VIEW FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Inititalisation Main-Dlg 
PROCEDURE Inititalisation :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEf Var LI_NBR      as  Int Init 30 no-undo. /* this is 2 define the numbrs of days 2b substract */
DEF VAR LL_Eagle AS LOG NO-UNDO.
DO WITH FRAME Main-Dlg:
    Find Polcom where POLCOM.Pol_SerNo = PI_PolSerno no-lock no-error.
      IF NOT AVAILABLE POLCOM THEN RETURN "NO-POLCOM".
    LL_Eagle = (LOOKUP(POLCOM.Product,"VE,VES") > 0).
    Find Subfyl Where SUBFYL.Sub_SerNo = PI_SubSerno no-lock no-error.
      IF NOT AVAILABLE SUBFYL THEN RETURN "NO-SUBFYL".
    IF CAN-FIND( FIRST UNPAID WHERE UNPAID.Prm_Status = "W"
                                AND UNPAID.Product = POLCOM.Product
                                AND UNPAID.Policy_NO = POLCOM.Policy_No 
                                AND UNPAID.ReferCOde = "POL#" NO-LOCK) THEN DO:
       MESSAGE "Policy still have Waiting for Collection Premiums!" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
    END.
    ASSIGN LD_Date = TODAY + 365
           LR_UnpaidRec = ?.
    FOR EACH UNPAID WHERE UNPAID.Prm_Status = "U"
                      AND UNPAID.Product = POLCOM.Product
                      AND UNPAID.Policy_NO = POLCOM.Policy_No 
                      AND UNPAID.ReferCOde = "POL#" NO-LOCK:
        IF LD_Date > UNPAID.DueDate THEN DO:
           ASSIGN LD_Date = UNPAID.DueDate
                  LR_UnpaidRec = RECID(UNPAID).
        END.
    END.
    IF LR_UnpaidRec = ? THEN DO:
       MESSAGE "Policy has No Unpaid Premiums!" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
    END.
    IF LL_Eagle THEN DO:
       if (POLCOM.Status_Code = "I" and 
           LD_Date < (today - Li_Nbr) and 
           Polcom.Col_Code ="VIE") OR
          GL_Develop then do:
          rs_Choice:disable("Résiliation").
          rs_Choice:disable ("Annulation avec Ristourne").
          rs_Choice:disable ("Annulation suite à une demande").
          rs_Choice:disable ("Lettre D'échéance").
          rs_Choice:enable ("Mise en Demeure").
          Assign rs_Choice:screen-value = "5"
                 rs_Choice.
       end.
       ELSE DO:
          MESSAGE "No Custom Forms available for this policy"
             VIEW-AS ALERT-BOX INFORMATION.
          RETURN "ERROR".
       END.   
    END.
    ELSE DO:
       If POLCOM.Status_Code = "C" and 
          SubFyl.Sub_Type = "7" and 
          Polcom.Col_Code <> "/21" then Do:
           rs_Choice:disable ("Résiliation").
           rs_Choice:enable ("Annulation avec Ristourne").
           rs_Choice:enable ("Annulation suite à une demande").
           rs_Choice:enable ("Lettre D'échéance").
           rs_Choice:disable ("Mise en Demeure").
           Assign rs_Choice:screen-value = "3"
                  rs_Choice.
       end.
       ELSE DO:
           if POLCOM.Status_Code = "I" and 
              LD_Date < (today - Li_Nbr) and 
              Polcom.Col_Code ="VIE" then do:
               rs_Choice:disable("Résiliation").
               rs_Choice:disable ("Annulation avec Ristourne").
               rs_Choice:disable ("Annulation suite à une demande").
               rs_Choice:disable ("Lettre D'échéance").
               rs_Choice:enable ("Mise en Demeure").
               Assign rs_Choice:screen-value = "5"
                      rs_Choice.
           end.
           ELSE DO:
               If POLCOM.Status_Code = "C" and 
                  Polcom.Col_code = "/21" then Do:
                   rs_Choice:enable("Résiliation").
                   rs_Choice:enable ("Annulation avec Ristourne").
                   rs_Choice:enable ("Annulation suite à une demande").
                   rs_Choice:disable ("Lettre D'échéance").
                   rs_Choice:disable ("Mise en Demeure").
                   Assign rs_Choice:screen-value = "1"
                          rs_Choice.
               END.    
               ELSE DO:
                   MESSAGE "No Custom Forms available for this policy"
                      VIEW-AS ALERT-BOX INFORMATION.
                   RETURN "ERROR".
                END.   
           END.
        END.
     END.
     ASSIGN f_dte = TODAY. 
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintWordDoc Main-Dlg 
PROCEDURE PrintWordDoc :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
Def VAR LC_EndNo        as  CHAR    INIT "" no-undo.
Def VAR LC_EndDte       as  CHAR    INIT "" no-undo.
Def VAR LC_EndAmt       as  CHAR    INIT "" no-undo.
DEF VAR LC_DTE          as  CHAR            no-undo.
DEF VAR LC_WordCaption  as  CHAR            no-undo.
DEF VAR LC_DocName      as  CHAR            no-undo.
DEF VAR LC_Cur          as  CHAR            no-undo.
DEF VAR LC_Name         as  CHAR            no-undo.
DEF VAR LC_Prod         as  CHAR            no-undo.
DEF VAR LC_Wording      as  CHAR            no-undo.
DEF VAR OFFSET          as  int             no-undo.
DEF VAR LL_flag         as  Log             no-undo.
DEF VAR Lc_Issue        as  Char  init ""   no-undo.
DEF VAR LC_Exp          as  Char  init ""   no-undo.
DEF VAR LC_Title        as  CHAr            no-undo.
Def VAR LC_PDte         as  CHAR            no-undo.
DEF VAR LC_UnpR         as  CHAR init ""    no-undo.
DEF VAR LC_UnpD         as  CHAR init ""    no-undo.
DEF VAR LC_Unpa         as  CHAR init ""    no-undo.
DEF VAR LC_YEAR         as  Char            no-undo.
DEF VAR LC_ADR          as  CHAR            no-undo.
DEF VAR LC_DT           as  DAte            no-undo.
DEf VAR LL_FLG          as  Log   init yes  no-undo.
Def VAR LC_X            as  Char            no-undo.
DEf VAR LC_Y            as  CHAR            no-undo.



DO WITH FRAME Main-Dlg:
    
    Assign Rs_Choice.

    Case RS_Choice:
         When 1 then Assign Lc_Docname = "Resil.doc".
         When 2 then Assign Lc_Docname = "Rist.doc".
         When 3 then Assign Lc_Docname = "Annul.doc".
         When 4 then Assign Lc_Docname = "Ech.doc".
         When 5 then Assign Lc_Docname = "MED.doc".
    end Case.
    
      ASSIGN cDocument      = GC_Dir + lc_DocName
             cOrgDocument   = {&Path_Name} + lc_DocName
             cDataFile      = GC_Dir + "Forms.dat"
             cMailMergeFile = GC_Dir + "FormsPrn.doc"
             cHeaderFile    = GC_Dir + "Forms.hdr"
             cHeaderFields  = "Name,PrntDte,Product,ProductCode,Policy,EndNo,EndDate,EndAmt,Date,Cur,Issue,Exp,WordAmt,UnpReceipt,UnpDueDte,UnpAmnt,Year,Adr".
      
      IF SEARCH(cDocument) = ? THEN
         OS-COPY VALUE(cOrgDocument) VALUE(cDocument).
         
      OUTPUT STREAM DataStream TO VALUE(cDataFile).  /* create data file */
      
      FIND Polcom       WHERE POLCOM.Pol_SerNo = PI_PolSerno no-lock no-error.
      FIND UNPAID Where RECID(UNPAID) = LR_UnpaidRec no-lock no-error.
      IF Available Polcom then DO:
           Find PRODUCT where PRODUCT.Product = POLCOM.Product no-lock no-error.
           If Available PRODUCT then Do:
               Find Persons where PERSONS.PIN = POLCOM.InsPIN no-lock no-error.
               If Available Persons then do:
                   IF PI_Subserno > 0 then Do:
                       Find SUBFYL where SUBFYL.Sub_SerNo = PI_SubSerno no-lock no-error.
                       If Available Subfyl then do:
                           Assign LC_EndNo  = string(SUBFYL.Endors_No,">>>>>>>>>9")
                                  LC_EndDte = string(year(SUBFYL.Inception),"9999") + " / " + string(month(SUBFYL.Inception),"99") + " / " + string(day(SUBFYL.Inception),"99")
                                  LC_EndAmt = string(absolute(SUBFYL.FC_Total),">>>>>>>>>>>9")
                                  LC_Issue  = string(year(SUBFYL.Issued),"9999") + " / " + string(month(SUBFYL.Issued),"99") + " / " + string(day(SUBFYL.Issued),"99")
                                  LC_Exp    = string(year(SUBFYL.Expiry),"99999") + " / " + string(month(SUBFYL.Expiry),"999") + " / " + string(day(SUBFYL.Expiry),"99999").
                       end. /* if avlble subfyl */
                   End.
                   
                   Find Codes where CODES.Tbl_Name = "Title" and CODES.Code = PERSONS.Per_Title no-lock no-error.
                   
                   If Available Codes then
                       Case li_lng:
                           When 2 then lc_title = CODES.Arb_Full.
                           When 1 then lc_title = CODES.Eng_Full.
                           When 3 then lc_title = CODES.Frn_Full.
                       End Case.
                   else lc_title = "".

/*                   If  trim(PERSONS.Arab_Name) <> "" then PERSONS.Per_Title /* lc_Title  */ + " " + PERSONS.Arab_Name. 
                   else */
                    Lc_Name = /* lc_Title*/ PERSONS.Per_Title + " " + PERSONS.FirstName + " " + PERSONS.Father + " " +  PERSONS.Family.
/*                   lc_Name = lc_Name /* + " [" + string(Polcom.InsPin,">>>>>>>9") + "]" */ . */
                       
                   Lc_Prod = PRODUCT.Arab_Desc .
                   
                   Find Address where ADDRESS.PIN = Polcom.Pin and ADDRESS.Adr_Seq = Polcom.Adr_Seq no-lock no-error.
                   If Available Address then Assign Lc_X = if (trim(ADDRESS.Adr_Line2) <> "" and trim(ADDRESS.Adr_Line1) <> "" ) then chr(10) else "" 
                                                    Lc_Y = if (trim(ADDRESS.Adr_Line3) <> "" and trim(ADDRESS.Adr_Line2) <> "") or (trim(ADDRESS.Adr_Line3) <> "" and trim(ADDRESS.Adr_Line1) <> "") then chr(10) else "" 
                                                    lc_adr = ADDRESS.Adr_Line1 + lc_X + ADDRESS.Adr_Line2 + LC_Y + ADDRESS.Adr_Line3.
                   
                   Find Currency where CURRENCY.Cur_Code = UNPAID.Cur_Code no-lock no-error.
                   If Available Currency then 
                           Lc_Cur = CURRENCY.Cur_AShort.

                   OFFSET = 0 . LL_FLAG = FALSE.
                   DO WHILE OFFSET <= LENGTH(STRING(ABSOLUTE(SUBFYL.FC_Total))) AND NOT LL_FLAG :
                       OFFSET = OFFSET + 1.
                       IF INTEGER(SUBSTR(STRING(ABSOLUTE(SUBFYL.FC_Total)),OFFSET)) <> 0 THEN LL_FLAG = TRUE.
                   END. 

                   case li_lng:
                       when 2 then RUN LIB\ArWORDING.P(input STRING(ABSOLUTE(SUBFYL.FC_Total)),input OFFSET, input-output LC_WORDING).
                       when 1 then Run LIB\WORDING.P(input STRING(ABSOLUTE(SUBFYL.FC_Total)),input OFFSET,input-output LC_WORDING).
                       when 3 then RUN LIB\FWORDING.P(input STRING(ABSOLUTE(SUBFYL.FC_Total)),input OFFSET,input-output LC_WORDING).
                   end Case.
                                      
                   Assign lc_pdte = string(year(Today),"9999") + " / " + string(month(Today),"99") + " / " + string(day(Today),"99")
                          LC_dTE  = IF DATE(F_DTE:SCREEN-VALUE) <> ? THEN string(year(date(F_DTE:SCREEN-VALUE)),"9999") + 
                                            " / " + string(month(date(F_DTE:SCREEN-VALUE)),"99") + " / " + string(day(date(F_DTE:SCREEN-VALUE)),"99") ELSE ""
                          LC_year = string(Year(Today),"9999").
                          
                   If Available Unpaid then do:
                        Find Subfyl where SUBFYL.Sub_SerNo = UNPAID.SerialNo no-lock no-error.
                        IF Available SUBFYL Then Assign lc_UnpR = string(SUBFYL.Endors_No)
                                                        Lc_UnpD = string(year(Unpaid.DueDate),"9999") + " / " + string(month(Unpaid.DueDate),"99") + " / " + string(day(Unpaid.DueDate),"99")
                                                        lc_UnpA = string(Absolute(UNPAID.TotalFC - UNPAID.PaidFC),">>>>>>>>>>>9").
                   End.
                   IF Rs_Choice = 5 then Do:
                        Find Polcom where POLCOM.Pol_SerNo = PI_PolSerno no-lock no-error.
                        MESSAGE " Are you sure you want to do a 'Mise en Demeure' to this policy ? "
                                view-as alert-box question buttons YES-NO 
                         Update LL_flg.
                        IF LL_Flag Then 
                            Run Update-Unpaid(output LL_flg). 
                    END.    
                   
                EXPORT STREAM DataStream DELIMITER "~t"
                         Lc_Name 
                         Lc_pdte
                         lc_Prod
                         PRODUCT.Product
                         Polcom.Policy_no
                         LC_EndNo
                         LC_EndDte
                         LC_ENDAmt
                         LC_DTE
                         lc_Cur
                         Lc_Issue
                         LC_Exp
                         lc_Wording
                         LC_UnpR
                         LC_UnpD
                         LC_UnpA
                         lc_year
                         lc_adr.
                         
                EXPORT STREAM DataStream DELIMITER "~t"
                         "" "" "" "" "" "" ""
                         "" "" "" "" "" "" ""
                         "" "" "" "".

               end. /* if avlble persons */
               
           end.
      END. /* if avlble polcom */
       
    
       OUTPUT STREAM DataStream CLOSE. /* close data file */ 


    If (rs_Choice = 5 and ll_flg ) or rs_choice <> 5 then Do:
           RUN MSWord(cDocument,         /* Main Document */
                      cHeaderFile,       /* File to use for Header Document */
                      cHeaderFields,     /* Fields In this Header Document */
                      cDataFile,         /* File that holds all the data */
                      cMailMergeFile,    /* File to hold new mail merge document */
                      LC_WordCaption). 
    
    end.    
end.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update-Unpaid Main-Dlg 
PROCEDURE Update-Unpaid :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF OUTPUT PARAMETER LL_Flg   AS LOG  NO-UNDO.

Up-Un:
DO Transaction:
    LL_Flg = yes.
    For each Unpaid where UNPAID.Prm_Status = "U" and UNPAID.Product = Polcom.Product 
           and UNPAID.Policy_No  = Polcom.Policy_No no-lock :
            
            Find B-Unpaid Where recid(b-unpaid) = recid(unpaid) exclusive-lock no-error.
            If Available b-Unpaid then 
                Assign UNPAID.Col_Code = "/21". 
            Else Do:
                Message "Someone is Locking The Unpaid File" Skip
                    "Transaction was Aborted!!!".
                Assign LL_flg = False.
                Undo Up-Un, Leave Up-Un.
            End.
    End.
    Find Polcom where Polcom.Pol_serno = Pi_PolSerno exclusive-lock no-error.
    If Available Polcom then Assign Polcom.Col_Code = "/21".
    Else Do:
        Message "Someone is Locking The Polcom File" Skip
            "Transaction was Aborted!!!".
        Assign LL_flg = False.
        Undo Up-Un, Leave Up-Un.    
    End.    
    Find Polcom where Polcom.Pol_serno = Pi_PolSerno no-lock no-error.    
End.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

