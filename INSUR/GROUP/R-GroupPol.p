{incl\sysvar.i}

/* ************************ DEFINE REPORT HERE  *********************** */
&SCOPED-DEFINE REP_NAME     "GrpPolicy"
&SCOPED-DEFINE REP_DESC     "Group Policy"
&SCOPED-DEFINE REP_TABLE    DOCPRINT
&SCOPED-DEFINE REP_SCOPE    T           /* T=Table R=Record */
&SCOPED-DEFINE PASS_RECID   no
&SCOPED-DEFINE REP_TYPE     "2"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   132
&SCOPED-DEFINE PAGE_LENGTH  60
&SCOPED-DEFINE HEADER_SIZE  12
&SCOPED-DEFINE PATH_NAME    ""
&SCOPED-DEFINE PROG_NAME    "R-GroupPol.p"
&SCOPED-DEFINE REP_TEMP     ""
&SCOPED-DEFINE REP_LIB      "insur\reports\medgulf\Reports0.prl"


{incl\MakeRep.i}
    
DEF VAR LC_RepLib           AS CHAR         NO-UNDO.
DEF VAR LC_RepName          AS CHAR         NO-UNDO.
DEF VAR LC_Filter           AS CHAR         NO-UNDO     FORMAT "X(512)" INIT "".
DEF VAR LC_FilterType       AS CHAR         NO-UNDO.
DEF VAR LC_Title            AS CHAR         NO-UNDO.
DEF VAR LC_OtherParameters  AS CHAR         NO-UNDO.
DEF VAR LC_TYPE             AS CHAR         NO-UNDO.
DEF VAR LI_Copies           AS INT          NO-UNDO.

DEF NEW SHARED TEMP-TABLE T-DOCDET          NO-UNDO     LIKE DOCDET . 
DEF VAR LI_GrpSerno         AS INT          NO-UNDO.
DEF VAR LI_SEQ1             AS INT  INIT 0  NO-UNDO.
DEF VAR LI_SEQ2             AS INT  INIT 0  NO-UNDO.

LI_GrpSerno = 1.


FIND FIRST GROUPS WHERE GROUPS.Grp_SerNo = LI_GrpSerno NO-LOCK NO-ERROR.
IF AVAILABLE GROUPS THEN DO:
    FOR EACH GRPPOL   WHERE GRPPOL.GRP_SERNO  = GROUPS.GRP_SERNO NO-LOCK,
        EACH GRPBNF   WHERE GRPBNF.Grp_Serial = GRPPOL.Grp_Serial NO-LOCK:
        FIND POLCOM   WHERE GRPBNF.Pol_SerNo  = POLCOM.Pol_SerNo NO-LOCK NO-ERROR.
        IF AVAILABLE POLCOM THEN DO:
             FOR EACH PRODUCT  WHERE PRODUCT.Product   = GRPBNF.Product NO-LOCK,
                 EACH GRPCVR   WHERE GRPCVR.Grp_Serial = GRPPOL.Grp_Serial 
                                 AND GRPCVR.GCV_BnfID  BEGINS GRPBNF.Major_Benefit NO-LOCK,
                 EACH GBOPTION WHERE GBOPTION.GB_Minor = GRPCVR.GCV_BnfID
                                 AND GBOPTION.GB_OptID = GRPCVR.GCV_OptID NO-LOCK,
                 EACH GBENEFIT WHERE GBENEFIT.GB_Minor = GRPCVR.GCV_BnfID NO-LOCK:                
                             CREATE T-DOCDET.
                             LI_SEQ1 = LI_SEQ1 + 1.
                             ASSIGN T-DOCDET.DocType     = GC_STATION + "GP"
                                    T-DOCDET.Pol_SerNo   = GROUPS.PIN
                                    T-DOCDET.Sub_SerNo   = GROUPS.GRP_SERNO
                                    T-DOCDET.Det_Type    = "CVR"
                                    T-DOCDET.Det_Seq     = LI_SEQ1
                                    T-DOCDET.Det_Section = "1"
                                    T-DOCDET.Det_Fld1    = TRIM(STRING(POLCOM.Pol_SerNo,">>>>>>>>9"))
                                    T-DOCDET.Det_Fld2    = STRING(GRPPOL.Inception)
                                    T-DOCDET.Det_Fld3    = STRING(GRPPOL.Expiry)
                                    T-DOCDET.Det_Fld4    = PRODUCT.PROD_DESC + "-" + GRPBNF.Product + "/" + TRIM(STRING(GRPBNF.Policy_No,">>>>>>>9"))
                                    T-DOCDET.Det_Fld5    = GRPCVR.GCV_BnfID + "-" + GRPCVR.GCV_OptID
                                    T-DOCDET.Det_Fld6    = GBENEFIT.GB_EngDesc + " " + GBOPTION.GB_OptEng.
            END.
        END.
     END.         
     FOR EACH GRPKTG OF GROUPS NO-LOCK,
         EACH CURRENCY WHERE CURRENCY.Cur_Code = GROUPS.Cur_Code NO-LOCK:
                             CREATE T-DOCDET.
                             LI_SEQ2 = LI_SEQ2 + 1.
                             ASSIGN T-DOCDET.DocType     = GC_STATION + "GP"
                                    T-DOCDET.Pol_SerNo   = GROUPS.PIN
                                    T-DOCDET.Sub_SerNo   = GROUPS.GRP_SERNO
                                    T-DOCDET.Det_Type    = "KTG"
                                    T-DOCDET.Det_Seq     = LI_SEQ2
                                    T-DOCDET.Det_Section = "2"
                                    T-DOCDET.Det_Fld1    = GRPKTG.Grp_Ktg
                                    T-DOCDET.Det_Fld2    = GRPKTG.Ktg_Desc
                                    T-DOCDET.Det_Fld3    = GRPKTG.KtgCvrList
                                    T-DOCDET.Det_Fld4    = STRING(GRPKTG.Min_BSI)
                                    T-DOCDET.Det_Fld5    = STRING(GRPKTG.Max_BSI)
                                    T-DOCDET.Det_Fld6    = CURRENCY.Cur_Short.
     END.
END.


OUTPUT TO C:\IMS\GRP.TXT.

FOR EACH DOCPRINT WHERE DOCPRINT.DOCTYPE BEGINS GC_STATION + "GP" EXCLUSIVE-LOCK:
    DELETE DOCPRINT.
END.

FOR EACH DOCDET WHERE DOCDET.DOCTYPE BEGINS GC_STATION + "GP" EXCLUSIVE-LOCK:
    DELETE DOCDET.
END.

DO TRANSACTION:
    CREATE DOCPRINT.
    ASSIGN DOCPRINT.DOCTYPE   = GC_STATION + "GP"  
           DOCPRINT.Pol_SerNo = GROUPS.PIN
           DOCPRINT.SUB_SERNO = LI_GrpSerno
           DOCPRINT.PRODUCT   = ""
           DOCPRINT.WORDDOC   = "GrpPol"
           DOCPRINT.WORDHDR   = "GrpPol"
           DOCPRINT.CREATEDON = TODAY 
           DOCPRINT.DOCLANG   = "0"
           DOCPRINT.ISPRINTED = NO
           DOCPRINT.PRINTEDBY = 0
           DOCPRINT.PRINTEDON = ?
           DOCPRINT.REPRINTBY = 0
           DOCPRINT.REPRINTON = ?
           DOCPRINT.REPRINTS  = 0.
END.

FOR EACH T-DOCDET NO-LOCK:
     CREATE DOCDET.
     ASSIGN DOCDET.DocType     = T-DOCDET.DocType
            DOCDET.Pol_SerNo   = T-DOCDET.Pol_SerNo
            DOCDET.Sub_SerNo   = T-DOCDET.Sub_SerNo
            DOCDET.Det_Type    = T-DOCDET.Det_Type
            DOCDET.Det_Seq     = T-DOCDET.Det_Seq 
            DOCDET.Det_Section = T-DOCDET.Det_Section
            DOCDET.Det_Fld1    = T-DOCDET.Det_Fld1
            DOCDET.Det_Fld2    = T-DOCDET.Det_Fld2
            DOCDET.Det_Fld3    = T-DOCDET.Det_Fld3
            DOCDET.Det_Fld4    = T-DOCDET.Det_Fld4
            DOCDET.Det_Fld5    = T-DOCDET.Det_Fld5
            DOCDET.Det_Fld6    = T-DOCDET.Det_Fld6.
     EXPORT DOCDET.
END.

OUTPUT CLOSE.


 ASSIGN
 LC_RepLib          = {&REP_LIB}
 LC_RepName         = {&REP_NAME}
 LC_Title           = {&Rep_Desc}
 LC_OtherParameters = ""
 LI_Copies          = 0   /* Set to 0 to enable the user to choose */
 LC_FilterType      = "O" /* O=Override   E=Entire report  S=use report filter   ?=get input from user */
 LC_Filter          = 'DOCPRINT.DOCTYPE BEGINS "' +  DOCPRINT.DOCTYPE + '"' + ' AND DOCPRINT.SUB_SERNO = ' + string(LI_GrpSerno).

   IF GL_DEVELOP THEN MESSAGE LC_RepLib  skip
                              LC_RepName skip
                              LC_Filter .
   
   /* Call the report engine routine: */
   run UTIL\r-print.w (LC_RepLib, LC_RepName, LC_Title, LC_FilterType, LC_Filter, LC_OtherParameters, LI_Copies).

/*
FOR EACH DOCDET WHERE DOCDET.DOCTYPE BEGINS GC_STATION + "GP" EXCLUSIVE-LOCK:
    DELETE DOCDET.
END.
FOR EACH DOCPRINT WHERE DOCPRINT.DOCTYPE BEGINS GC_STATION + "GP" EXCLUSIVE-LOCK:
    DELETE DOCPRINT.
END.
*/
