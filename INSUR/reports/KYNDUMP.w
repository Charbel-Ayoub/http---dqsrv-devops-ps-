&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
{incl\sysvar.i}
{incl\getprog.i}
{incl\dq-lookup.i}
{insur\prod\alp\kyncvrs.i}

&SCOPED-DEFINE MENU_RUN     yes

&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRUN.i}
&ELSE
&IF "{&MENU_RUN}" = "yes" &THEN
{incl\process.i}
&ENDIF
&ENDIF

&SCOPED-DEFINE MODULE        "KYNDUMP"
&SCOPED-DEFINE REP_NAME      ""
&SCOPED-DEFINE REP_DESC      ""
&SCOPED-DEFINE PATH_NAME     "insur\reports\"
&SCOPED-DEFINE PROG_NAME     "KYNDUMP.W"
&SCOPED-DEFINE REP_TEMP       ""
&SCOPED-DEFINE REP_LIB        ""
&SCOPED-DEFINE FRAME-NAME     "Main-Dlg"

&SCOPED-DEFINE DOCUMENTS-DIR "_DOCUMENTS-DIR"

DEF VAR LL_Halted           AS LOG  NO-UNDO.
DEF VAR LC_Work             AS CHAR NO-UNDO.
DEF VAR LL_Work             AS LOG  NO-UNDO.
DEF VAR LI_Work             AS INT  NO-UNDO.
DEF VAR LC_Option           AS CHAR NO-UNDO.

DEF VAR DirName             AS CHAR NO-UNDO.
DEF VAR LC_IMP_D            AS CHAR NO-UNDO.

DEF STREAM T-STREAM.

DEF TEMP-TABLE TT_Info NO-UNDO
    FIELD Counter               AS INT
    FIELD Policy_No             AS INT
    FIELD Product               AS CHAR
    FIELD HolderPIN             AS INT
    FIELD HolderName            AS CHAR
    FIELD InsPIN                AS INT
    FIELD InsName               AS CHAR
    FIELD InsSex                AS CHAR
    FIELD InsDOB                AS CHAR
    FIELD InsProf               AS INT
    FIELD InsProfDesc           AS CHAR
    FIELD ProtectedIncome       AS DEC
    FIELD HolderRegionCode      AS CHAR
    FIELD HolderRegionDesc      AS CHAR
    FIELD Issued                AS CHAR
    FIELD Inception             AS CHAR
    FIELD Expiry                AS CHAR
    FIELD Status_Code           AS CHAR
    FIELD Status_Date           AS CHAR
    FIELD LastUpdate            AS CHAR
    FIELD PolAge                AS INT
    FIELD PayFRQ                AS CHAR
    FIELD PayMode               AS CHAR
    /*-COVER--------------------------*/
    FIELD DeathSI               AS DEC
    FIELD DeathRatio            AS DEC
    FIELD AddRatio              AS DEC 
    FIELD AddYrs                AS INT
    FIELD PTDSI                 AS DEC
    FIELD PTDRatio              AS DEC
    FIELD AccSI                 AS DEC
    FIELD AccRatio              AS DEC
    FIELD WARSI                 AS DEC
    FIELD WARRatio              AS DEC
    /*--------------------------------*/
    FIELD AgtCode               AS CHAR
    FIELD AgtLevel              AS CHAR
    FIELD CY                    AS CHAR
    /*-FUND REPARTITION---------------*/
    FIELD Fund1                 AS CHAR
    FIELD Fund1Perc             AS CHAR
    FIELD Fund2                 AS CHAR
    FIELD Fund2Perc             AS CHAR
    FIELD Fund3                 AS CHAR
    FIELD Fund3Perc             AS CHAR
    FIELD Fund4                 AS CHAR
    FIELD Fund4Perc             AS CHAR
    FIELD Fund5                 AS CHAR
    FIELD Fund5Perc             AS CHAR
    /*-------------------------------*/
    FIELD NoPayOpt              AS CHAR
    FIELD KYNETCard             AS CHAR
    FIELD Joined                AS CHAR
    FIELD Renewable             AS CHAR
    /*-CHILDS------------------------*/
    FIELD CH1Name               AS CHAR    
    FIELD CH1DOB                AS CHAR
    FIELD CH2Name               AS CHAR    
    FIELD CH2DOB                AS CHAR
    FIELD CH3Name               AS CHAR    
    FIELD CH3DOB                AS CHAR
    FIELD CH4Name               AS CHAR    
    FIELD CH4DOB                AS CHAR
    FIELD CH5Name               AS CHAR    
    FIELD CH5DOB                AS CHAR
    /*-------------------------------*/
    INDEX  Product Policy_No.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS btn_generate Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS FC_HDR LC_Status 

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

DEFINE BUTTON btn_generate 
     LABEL "Generate" 
     SIZE 15 BY 1.14.

DEFINE VARIABLE FC_HDR AS CHARACTER FORMAT "X(256)":U INITIAL "ALP Monthly Statistics" 
     VIEW-AS FILL-IN 
     SIZE 32.6 BY 1.05
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U INITIAL "Press the Generate Button to Start Generating the Report." 
     VIEW-AS FILL-IN NATIVE 
     SIZE 105.8 BY 1.14
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     FC_HDR AT ROW 2.05 COL 38 COLON-ALIGNED NO-LABEL
     LC_Status AT ROW 5.05 COL 4.6 NO-LABEL
     btn_generate AT ROW 6.95 COL 38.6
     Btn_Cancel AT ROW 6.95 COL 58
     SPACE(40.39) SKIP(1.04)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Kynetic Dump"
         CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
                                                                        */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE
       FRAME Main-Dlg:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN FC_HDR IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       FC_HDR:READ-ONLY IN FRAME Main-Dlg        = TRUE.

/* SETTINGS FOR FILL-IN LC_Status IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Kynetic Dump */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Kynetic Dump */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Kynetic Dump */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Main-Dlg
ON CHOOSE OF Btn_Cancel IN FRAME Main-Dlg /* Cancel */
DO:
  /*APPLY "CLOSE" TO THIS-PROCEDURE. */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME btn_generate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL btn_generate Main-Dlg
ON CHOOSE OF btn_generate IN FRAME Main-Dlg /* Generate */
DO:
    FOR EACH TT_Info:
        DELETE TT_Info.
    END.
   
    RUN Generate.
    RUN DumpAll.

    ASSIGN Btn_Cancel:LABEL = "Close"                                                                     
           LC_Status:SCREEN-VALUE = "Dump File was Created Under " + DirName + "\KYNDUMP" 
                                                                             + STRING(DAY(TODAY),"99")
                                                                             + STRING(MONTH(TODAY),"99") 
                                                                             + STRING(YEAR(TODAY),"9999")     
                                                                             + ".TXT".                                  
           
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
   RUN Initialize.
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.

   RUN enable_UI.
   WAIT-FOR CHOOSE OF Btn_Cancel IN FRAME {&FRAME-NAME}.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DumpAll Main-Dlg 
PROCEDURE DumpAll :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
ASSIGN LC_IMP_D = DirName + "\KYNDUMP" 
                          + STRING(DAY(TODAY),"99")
                          + STRING(MONTH(TODAY),"99") 
                          + STRING(YEAR(TODAY),"9999")     
                          + ".TXT".

OUTPUT STREAM T-STREAM TO VALUE(LC_IMP_D).

EXPORT STREAM T-STREAM DELIMITER "|"
                    "Counter"
                    "Product"
                    "Policy"  
                    "Holder PIN"
                    "Holder Name"
                    "Holder Reg. Code"
                    "Holder Reg. Desc"
                    "Ins PIN"
                    "Ins Name"
                    "Ins Sex" 
                    "Ins DOB"
                    "Ins Prof"
                    "Prof Description"
                    "Issued"
                    "Inception"
                    "Expiry"
                    "Status"     
                    "Status Date"     
                    "Last Update"
                    "Policy Age"
                    "Pay FRQ"
                    "Pay Mode"
                    "Agt Code"
                    "Agt Level"
                    "No Payment Option"
                    "KYNET Card"
                    "Renewable"
                    "Joined"
                    "C/Y"
                    "Prot. Income"
                    "Death SI"
                    "Death Sub Ratio"
                    "Add. Ratio"
                    "Add. # yrs"
                    "PTD SI"
                    "PTD Sub Ratio"
                    "Acc SI"
                    "Acc Add. Ratio"
                    "WAR SI"
                    "WAR Add. Ratio"
                    "Child1 Name"
                    "Child1 DOB" 
                    "Child2 Name"
                    "Child2 DOB" 
                    "Child3 Name"
                    "Child3 DOB" 
                    "Child4 Name"
                    "Child4 DOB" 
                    "Child5 Name"
                    "Child5 DOB"                    
                    "Fund1"
                    "Fund1 Perc"
                    "Fund2"
                    "Fund2 Perc"
                    "Fund3"
                    "Fund3 Perc"
                    "Fund4"
                    "Fund4 Perc"
                    "Fund5"
                    "Fund5 Perc".                    
                   
    
FOR EACH TT_INFO NO-LOCK :
    EXPORT STREAM t-Stream DELIMITER "|"                
        TT_INFO.Counter              
        TT_INFO.Product
        TT_INFO.Policy_No                                  
        TT_INFO.HolderPIN      
        TT_INFO.HolderName
        TT_INFO.HolderRegionCode     
        TT_INFO.HolderRegionDesc     
        TT_INFO.InsPIN               
        TT_INFO.InsName              
        TT_INFO.InsSex               
        TT_INFO.InsDOB               
        TT_INFO.InsProf
        TT_INFO.InsProfDesc
        TT_INFO.Issued               
        TT_INFO.Inception            
        TT_INFO.Expiry               
        TT_INFO.Status_Code          
        TT_INFO.Status_Date          
        TT_INFO.LastUpdate
        TT_INFO.PolAge
        TT_INFO.PayFRQ               
        TT_INFO.PayMode
        TT_INFO.AgtCode              
        TT_INFO.AgtLevel
        TT_INFO.NoPayOpt
        TT_INFO.KYNETCard
        TT_INFO.Renewable
        TT_INFO.Joined
        TT_INFO.CY    
        TT_INFO.ProtectedIncome
        TT_INFO.DeathSI   
        TT_INFO.DeathRatio
        TT_INFO.AddRatio
        TT_INFO.AddYrs
        TT_INFO.PTDSI     
        TT_INFO.PTDRatio  
        TT_INFO.AccSI     
        TT_INFO.AccRatio  
        TT_INFO.WARSI     
        TT_INFO.WARRatio
        TT_INFO.CH1Name
        TT_INFO.CH1DOB
        TT_INFO.CH2Name
        TT_INFO.CH2DOB
        TT_INFO.CH3Name
        TT_INFO.CH3DOB
        TT_INFO.CH4Name
        TT_INFO.CH4DOB
        TT_INFO.CH5Name
        TT_INFO.CH5DOB
        TT_INFO.Fund1
        TT_INFO.Fund1Perc
        TT_INFO.Fund2
        TT_INFO.Fund2Perc
        TT_INFO.Fund3
        TT_INFO.Fund3Perc
        TT_INFO.Fund4
        TT_INFO.Fund4Perc
        TT_INFO.Fund5
        TT_INFO.Fund5Perc.  
        
END.

OUTPUT STREAM T-STREAM CLOSE.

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
  DISPLAY FC_HDR LC_Status 
      WITH FRAME Main-Dlg.
  ENABLE btn_generate Btn_Cancel 
      WITH FRAME Main-Dlg.
  VIEW FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Generate Main-Dlg 
PROCEDURE Generate :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR I               AS INT  NO-UNDO.
DEF VAR J               AS INT  NO-UNDO.
DEF VAR LC_InsName      AS CHAR NO-UNDO.
DEF VAR LC_HolderName   AS CHAR NO-UNDO.
DEF VAR LC_Fnd          AS CHAR NO-UNDO.
DEF VAR LC_Val          AS CHAR NO-UNDO.
DEF VAR LI_I            AS INT  NO-UNDO.
DEF VAR LC_ProfDesc     AS CHAR NO-UNDO.
DEF VAR LC_NONPAY       AS CHAR NO-UNDO.
DEF VAR LC_DESC         AS CHAR NO-UNDO.
DEF VAR LC_Joined       AS CHAR NO-UNDO.
DEF VAR LC_CODE         AS CHAR NO-UNDO.
DEF VAR LC_NoPayOpt     AS CHAR NO-UNDO.
DEF VAR LC_Renew        AS CHAR NO-UNDO.
DEF VAR LC_KYNET        AS CHAR NO-UNDO.
DEF BUFFER B-ALPINS     FOR ALPINS.

DO WITH  FRAME Main-Dlg:
    ASSIGN LC_DESC  = "Automatic Premium Loan(full cover),Extended Death Term Cover,Pure Extented Investment"
           LC_CODE  = "A,B,C".

    FOR EACH PRODUCT WHERE PRODUCT.ALPRODUCT 
                       /*AND PRODUCT.Product = "KPP"*/ NO-LOCK,
        EACH POLCOM WHERE POLCOM.Rec_Type = "1"
                      AND POLCOM.Product  = PRODUCT.Product NO-LOCK,
        EACH SMAALP WHERE SMAALP.POL_SERNO = POLCOM.POL_SERNO NO-LOCK,
        EACH ALPINS WHERE ALPINS.POL_SERNO = POLCOM.POL_SERNO NO-LOCK:

        CREATE TT_INFO.     
        
        /* HOLDER NAME*/
        FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
        IF AVAIL PERSONS THEN DO:
            ASSIGN LC_HolderName = {incl\FullName.i}.            
        END.
        ELSE DO:
            ASSIGN LC_HolderName = "".
        END.

        /* INS NAME*/
        FIND PERSONS WHERE PERSONS.PIN = ALPINS.PIN NO-LOCK NO-ERROR.
        IF AVAIL PERSONS THEN DO:
            ASSIGN LC_InsName = {incl\FullName.i}.            
        END.
        ELSE DO:
            ASSIGN LC_InsName = "".
        END.

        /* HOLDER REGION*/
        FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
        IF AVAIL PERSONS THEN DO:
            FIND ADDRESS WHERE ADDRESS.Adr_Seq = PERSONS.COL_ADR
                           AND ADDRESS.PIN     = PERSONS.PIN NO-LOCK NO-ERROR.
            IF AVAIL ADDRESS THEN DO:
                ASSIGN TT_INFO.HolderRegionCode = ADDRESS.Loc_Code.

                FIND LOCATION WHERE LOCATION.Loc_Code = ADDRESS.Loc_Code NO-LOCK NO-ERROR.
                IF AVAIL LOCATION THEN DO:
                    ASSIGN TT_INFO.HolderRegionDesc = REPLACE(LOCATION.Latin_Name,",","-").
                END.
                ELSE DO:
                    ASSIGN TT_INFO.HolderRegionDesc = "".
                END.                       
            END.
            ELSE DO:
                ASSIGN TT_INFO.HolderRegionCode = ""
                       TT_INFO.HolderRegionDesc = "".
            END.        
        END.        

            
        /* RENEWABILITY */
        FIND ALPTRM WHERE ALPTRM.POL_SERNO = POLCOM.POL_SERNO NO-LOCK NO-ERROR.
        IF AVAIL ALPTRM THEN DO:
            ASSIGN LC_RENEW = DQ-LOOKUP("RENEW",ALPTRM.TRM_param,"no","=|").  
        END.
        ELSE DO:
            ASSIGN LC_RENEW = "no".  
        END.
                
        /* KYNET, NON PAY OPT*/
        ASSIGN LC_NONPAY = dq-lookup("Non-Payment",SMAALP.Ret_reason,"","=|")
               LC_KYNET  = DQ-LOOKUP("KYNET",SMAALP.DATA_LOC,"No","=|").  

        IF LC_NONPAY <> "" THEN DO:
            ASSIGN LC_NoPayOpt = ENTRY(LOOKUP(LC_NONPAY,LC_CODE),LC_DESC).
        END.
        ELSE DO:
            ASSIGN LC_NoPayOpt = "".
        END.


        /* FUND REPARTITION */
        IF NUM-ENTRIES(SMAALP.PrmFnd,"|") >4 THEN DO:
            ASSIGN LC_Fnd    = ENTRY(3,SMAALP.PrmFnd,"|")
                   LC_Val    = ENTRY(4,SMAALP.PrmFnd,"|").

            DO LI_I = 1 TO NUM-ENTRIES(LC_Fnd):
                CASE LI_I:
                    WHEN 1 THEN DO:
                        ASSIGN TT_INFO.Fund1     = ENTRY(LI_I,LC_Fnd)
                               TT_INFO.Fund1Perc = ENTRY(LI_I,LC_Val).
                    END.
                    WHEN 2 THEN DO:
                        ASSIGN TT_INFO.Fund2     = ENTRY(LI_I,LC_Fnd)
                               TT_INFO.Fund2Perc = ENTRY(LI_I,LC_Val).
                    END.
                    WHEN 3 THEN DO:
                        ASSIGN TT_INFO.Fund3     = ENTRY(LI_I,LC_Fnd)
                               TT_INFO.Fund3Perc = ENTRY(LI_I,LC_Val).
                    END.
                    WHEN 4 THEN DO:
                        ASSIGN TT_INFO.Fund4     = ENTRY(LI_I,LC_Fnd)
                               TT_INFO.Fund4Perc = ENTRY(LI_I,LC_Val).
                    END.
                    WHEN 5 THEN DO:
                        ASSIGN TT_INFO.Fund5     = ENTRY(LI_I,LC_Fnd)
                               TT_INFO.Fund5Perc = ENTRY(LI_I,LC_Val).
                    END.
                END CASE.                
            END.            
        END.
        
               
        /* CHILDREN INFO */
        ASSIGN J = 1.
        FOR EACH ALPDPND WHERE ALPDPND.POL_SERNO = POLCOM.POL_SERNO NO-LOCK:            
            CASE J:
                WHEN 1 THEN DO:
                    ASSIGN TT_INFO.CH1Name = (IF ALPDPND.DP_Name <> ? THEN REPLACE(ALPDPND.DP_Name,",","") ELSE "")
                           TT_INFO.CH1DOB  = (IF ALPDPND.DP_DOB <> ?  THEN STRING(ALPDPND.DP_DOB,"99/99/9999") ELSE "").
                END.
                WHEN 2 THEN DO:
                    ASSIGN TT_INFO.CH2Name = (IF ALPDPND.DP_Name <> ? THEN REPLACE(ALPDPND.DP_Name,",","") ELSE "")
                           TT_INFO.CH2DOB  = (IF ALPDPND.DP_DOB <> ?  THEN STRING(ALPDPND.DP_DOB,"99/99/9999") ELSE "").
                END.
                WHEN 3 THEN DO:
                    ASSIGN TT_INFO.CH3Name = (IF ALPDPND.DP_Name <> ? THEN REPLACE(ALPDPND.DP_Name,",","") ELSE "")
                           TT_INFO.CH3DOB  = (IF ALPDPND.DP_DOB <> ?  THEN STRING(ALPDPND.DP_DOB,"99/99/9999") ELSE "").
                END.
                WHEN 4 THEN DO:
                    ASSIGN TT_INFO.CH4Name = (IF ALPDPND.DP_Name <> ? THEN REPLACE(ALPDPND.DP_Name,",","") ELSE "")
                           TT_INFO.CH4DOB  = (IF ALPDPND.DP_DOB <> ?  THEN STRING(ALPDPND.DP_DOB,"99/99/9999") ELSE "").
                END.
                WHEN 5 THEN DO:
                    ASSIGN TT_INFO.CH5Name = (IF ALPDPND.DP_Name <> ? THEN REPLACE(ALPDPND.DP_Name,",","") ELSE "")
                           TT_INFO.CH5DOB  = (IF ALPDPND.DP_DOB <> ?  THEN STRING(ALPDPND.DP_DOB,"99/99/9999") ELSE "").
                END.
            END CASE.
            ASSIGN J = J + 1.
        END.        
                                             

        /* 2 INSURED ?*/
        IF ALPINS.PIN = POLCOM.InsPIN THEN DO:
            TT_INFO.Counter = 1.
        END.
        ELSE DO:
            TT_INFO.Counter = 2.
        END.

        ASSIGN TT_INFO.InsSex   = ALPINS.Gender
               TT_INFO.InsDOB   = STRING(ALPINS.InsDOB,"99/99/9999")
               TT_INFO.InsProf  = ALPINS.Prof_code.

        /* PROFESSION */
        FIND PROFESSION WHERE PROFESSION.Prof_Code = ALPINS.Prof_Code NO-LOCK NO-ERROR.
        IF AVAIL PROFESSION THEN DO:
            ASSIGN LC_ProfDesc = PROFESSION.Prof_Desc.
        END.
        ELSE DO:
            ASSIGN LC_ProfDesc = "".
        END.
        
        /**COVERS*****************************************************************/
        /* DEATH */
        FIND ALPINSCVR WHERE ALPINSCVR.POL_SERNO = POLCOM.POL_SERNO
                         AND ALPINSCVR.PIN       = ALPINS.PIN
                         AND ALPINSCVR.COVER     = {&DEATH_CVR_CODE} NO-LOCK NO-ERROR.
        IF AVAIL ALPINSCVR THEN DO:
            ASSIGN TT_INFO.DeathSI    = ALPINSCVR.SI_Amt
                   TT_INFO.DeathRatio = ALPINSCVR.CvrSubr
                   TT_INFO.AddRatio   = ALPINSCVR.ADD_Subr
                   TT_INFO.AddYr      = ALPINSCVR.Add_Subryr.        
        END.        

        /* PTD */
        FIND ALPINSCVR WHERE ALPINSCVR.POL_SERNO = POLCOM.POL_SERNO
                         AND ALPINSCVR.PIN       = ALPINS.PIN
                         AND ALPINSCVR.COVER     = {&PTD_CVR_CODE} NO-LOCK NO-ERROR.
        IF AVAIL ALPINSCVR THEN DO:
            ASSIGN TT_INFO.PTDSI    = ALPINSCVR.SI_Amt
                   TT_INFO.PTDRatio = ALPINSCVR.CvrSubr.        
        END.        

        /* Acc */
        FIND ALPINSCVR WHERE ALPINSCVR.POL_SERNO = POLCOM.POL_SERNO
                         AND ALPINSCVR.PIN       = ALPINS.PIN
                         AND ALPINSCVR.COVER     = {&ACC_CVR_CODE} NO-LOCK NO-ERROR.
        IF AVAIL ALPINSCVR THEN DO:
            ASSIGN TT_INFO.AccSI    = ALPINSCVR.SI_Amt
                   TT_INFO.AccRatio = ALPINSCVR.CvrSubr.        
        END.        

        /* WAR */
        FIND ALPINSCVR WHERE ALPINSCVR.POL_SERNO = POLCOM.POL_SERNO
                         AND ALPINSCVR.PIN       = ALPINS.PIN
                         AND ALPINSCVR.COVER     = {&WAR_CVR_CODE} NO-LOCK NO-ERROR.
        IF AVAIL ALPINSCVR THEN DO:
            ASSIGN TT_INFO.WARSI    = ALPINSCVR.SI_Amt
                   TT_INFO.WARRatio = ALPINSCVR.CvrSubr.        
        END.        

        /* Joined? */
        FIND FIRST B-ALPINS WHERE B-ALPINS.POL_SERNO = POLCOM.POL_SERNO 
                              AND B-ALPINS.PIN      <> ALPINS.PIN NO-LOCK NO-ERROR.
        IF AVAIL B-ALPINS THEN DO:
            ASSIGN LC_Joined = "Yes".
        END.
        ELSE DO:
            ASSIGN LC_Joined = "No".
        END.



        /*************************************************************************/

        
                     
        ASSIGN TT_INFO.Policy_No        = POLCOM.Policy_No
               TT_INFO.Product          = POLCOM.Product
               TT_INFO.HolderPIN        = POLCOM.PIN
               TT_INFO.HolderName       = LC_HolderName 
               TT_INFO.InsPIN           = ALPINS.PIN
               TT_INFO.InsName          = LC_InsName
               TT_INFO.InsProfDesc      = LC_ProfDesc
               TT_INFO.PolAge           = SMAALP.Pol_Year
               TT_INFO.Joined           = LC_Joined 
               TT_INFO.Issued           = STRING(POLCOM.Issued,"99/99/9999")
               TT_INFO.Inception        = STRING(POLCOM.Inception,"99/99/9999")
               TT_INFO.Expiry           = STRING(POLCOM.Expiry,"99/99/9999")
               TT_INFO.Status_Code      = POLCOM.Status_Code
               TT_INFO.Status_Date      = STRING(POLCOM.Status_Date,"99/99/9999")
               TT_INFO.LastUpdate       = STRING(SMAALP.LstUpd,"99/99/9999")
               TT_INFO.PayFRQ           = POLCOM.Pay_FRQ
               TT_INFO.PayMode          = POLCOM.Pay_Mode
               TT_INFO.AgtCode          = POLCOM.Agt_Code
               TT_INFO.AgtLevel         = POLCOM.Level
               TT_INFO.CY               = POLCOM.Cur_Code
               TT_INFO.ProtectedIncome  = SMAALP.Income
               TT_INFO.NoPayOpt         = LC_NoPayOpt
               TT_INFO.Renewable        = LC_Renew               
               TT_INFO.KYNETCard        = LC_KYNET.

        
        /*I = I + 1.
        IF I = 10 THEN LEAVE.*/
        RUN SetProgressBar(1).      
    END.
    
END.


RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Initialize Main-Dlg 
PROCEDURE Initialize :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-DLG:
   
    RUN lib\GetParam.p ("_SYSTEM.INI", {&DOCUMENTS-DIR}, OUTPUT LC_IMP_D).
    IF RETURN-VALUE <> "" THEN RETURN "ERROR".
    
    ASSIGN DirName  = LC_IMP_D + "\insur".
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetProgressBar Main-Dlg 
PROCEDURE SetProgressBar :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR PB_NRecords                 AS INT.
DEF INPUT PARAMETER iIncrementValue AS INT   NO-UNDO.

DO WITH FRAME Main-Dlg:
   IF iIncrementValue = 0 THEN
      ASSIGN LC_STATUS   = "Wait..."
             PB_NRecords = 0.
   ELSE
      ASSIGN PB_NRecords = PB_NRecords + iIncrementValue.
      
  /* IF PB_NRecords MODULO 5 = 0 THEN DO:*/
      LC_STATUS = LC_STATUS + ">".
      DISPLAY LC_STATUS.
      IF LENGTH(LC_STATUS) > 85 THEN 
         LC_STATUS = "".
   /*END.*/
      
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

