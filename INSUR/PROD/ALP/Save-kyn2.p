/*
   SAVE KYN2 kynetic products
*/

DEF SHARED TEMP-TABLE T-POLCOM    NO-UNDO LIKE POLCOM.
DEF SHARED TEMP-TABLE T-POLSPCL   NO-UNDO LIKE POLSPCL.
DEF SHARED TEMP-TABLE T-ALPDPND   NO-UNDO LIKE ALPDPND.

{INSUR\PROD\ALP\kyn-prfnd.i}
{INSUR\PROD\ALP\kyn-smaalp.i}
{INSUR\PROD\ALP\kyn-alpins1.i}
{INSUR\PROD\ALP\kyn-alpins2.i}
{INSUR\PROD\ALP\KYN-ALPINS3.i}
{INSUR\PROD\ALPSTR.I "SHARED"}
{INSUR\PROD\ALP\KYNCVRS.I}
{INCL\SYSVAR.I}
{incl\GetProg.i}
{incl\dq-lookup.i}

DEF VAR lFleetPrd   AS CHAR NO-UNDO.
DEF VAR lFleetSeq   AS INT  NO-UNDO.
DEF VAR Li_Work     AS INT  NO-UNDO.

DEF VAR LI_ORG_INCOME      AS DEC      NO-UNDO.
DEF VAR LI_ORG_CVRA_PCT    AS INT      NO-UNDO.
DEF VAR LI_ORG_CVRB_PCT    AS INT      NO-UNDO.
DEF VAR LI_ORG_CVRC_PCT    AS INT      NO-UNDO.
DEF VAR LI_ORG_CVRA_AMT    AS DEC      NO-UNDO.
DEF VAR LI_ORG_CVRB_AMT    AS DEC      NO-UNDO.
DEF VAR LI_ORG_CVRC_AMT    AS DEC      NO-UNDO.

    FIND FIRST T-POLCOM  NO-WAIT NO-ERROR.
    FIND FIRST T-SMAALP  NO-WAIT NO-ERROR.
    FIND FIRST T-ALPINS1 NO-WAIT NO-ERROR.
    FIND FIRST T-ALPINS2 NO-WAIT NO-ERROR.
    FIND FIRST T-ALPINS3 NO-WAIT NO-ERROR.
    FIND FIRST T-STRALP  NO-LOCK NO-ERROR.
    
    ASSIGN lFleetPrd = t-smaalp.Fleet_Main
           lFleetSeq = t-smaalp.Fleet_Strno.

    ASSIGN LI_ORG_INCOME    = DEC(DQ-LOOKUP("ORG_INCOME", T-SMAALP.AMND_DATA, "0", "=|"))
           LI_ORG_CVRA_AMT  = DEC(DQ-LOOKUP("ORG_CVRA_AMT", T-SMAALP.AMND_DATA, "0", "=|")) 
           LI_ORG_CVRB_AMT  = DEC(DQ-LOOKUP("ORG_CVRB_AMT", T-SMAALP.AMND_DATA, "0", "=|")) 
           LI_ORG_CVRC_AMT  = DEC(DQ-LOOKUP("ORG_CVRC_AMT", T-SMAALP.AMND_DATA, "0", "=|")) 
           LI_ORG_CVRA_PCT  = INT(DQ-LOOKUP("ORG_CVRA_PCT", T-SMAALP.AMND_DATA, "0", "=|")) 
           LI_ORG_CVRB_PCT  = INT(DQ-LOOKUP("ORG_CVRB_PCT", T-SMAALP.AMND_DATA, "0", "=|")) 
           LI_ORG_CVRC_PCT  = INT(DQ-LOOKUP("ORG_CVRC_PCT", T-SMAALP.AMND_DATA, "0", "=|")).

    
    /************ TO UPDATE POLCOM RECORD***************************/
    ASSIGN T-POLCOM.Nbr_Risks = 1.
    IF T-SMAALP.TRMP_PIN > 0 THEN DO:
        
       ASSIGN T-POLCOM.ANL_PREMIUM = T-POLCOM.ANL_PREMIUM + T-SMAALP.TRMP_ANLPRM
              T-POLCOM.NET_FRQ     = T-POLCOM.NET_FRQ     + T-SMAALP.TRMP_FRQPRM
              T-POLCOM.Nbr_Risks   = 2.
    END.
    ASSIGN T-POLCOM.InsPin = T-ALPINS1.PIN
           T-POLCOM.STR_NO = t-smaalp.Fleet_Strno
           T-POLCOM.Spc_Com = TRUE
           T-POLCOM.Nbr_Covers = 1
           T-POLCOM.EXPIRY = T-POLCOM.INCEPTION
           T-POLCOM.Next_Premium = T-POLCOM.INCEPTION
           Li_Work = MAX(INDEX("M Q  H     Y",T-polcom.pay_frq),1).
    RUN LIB\ADDMTH.P(INPUT-OUTPUT T-POLCOM.EXPIRY, (T-SMAALP.CNTRPRD * 12)).
    RUN LIB\ADDMTH.P(INPUT-OUTPUT T-POLCOM.Next_Premium, Li_work).
    IF T-STRALP.JointLife AND AVAILABLE T-ALPINS2 AND T-ALPINS2.PIN > 0 THEN ASSIGN T-POLCOM.Nbr_Risks = 2.
    IF t-smaalp.acc_pct > 0 THEN ASSIGN T-POLCOM.Nbr_Covers = T-POLCOM.Nbr_Covers + 1.
    IF t-smaalp.war_pct > 0 THEN ASSIGN T-POLCOM.Nbr_Covers = T-POLCOM.Nbr_Covers + 1.
    IF T-SMAALP.CVR_DTHPTD <> "*" THEN ASSIGN T-POLCOM.Nbr_Covers = T-POLCOM.Nbr_Covers + 1.
    IF T-POLCOM.Nbr_Risks = 1 THEN ASSIGN T-POLCOM.Fac_Share2 = 0.

    /**************** TO CREATE OR UPDATE SMAALP RECORD***************************************/
    
    IF T-STRALP.ApplyCoverA = "N" THEN ASSIGN T-smaalp.cvra_pct  = 0
                                              T-SMAALP.CvrA_amt  = 0
                                              T-SMAALP.CvrA_var  = 0.
    IF T-STRALP.ApplyCoverB = "N" THEN ASSIGN T-smaalp.cvrb_pct  = 0
                                              T-SMAALP.CvrB_amt  = 0
                                              T-SMAALP.CvrB_var  = 0
                                              T-SMAALP.CVRB_MTH  = 0.
    IF T-STRALP.ApplyCoverC = "N" THEN ASSIGN t-smaalp.cvrC_pct  = 0
                                              T-SMAALP.CvrC_amt  = 0
                                              T-SMAALP.CvrC_var  = 0
                                              T-SMAALP.MAX_CHILD = 0.
    IF T-SMAALP.CVRA_PCT > 0 THEN DO:
          IF LI_ORG_INCOME <> T-SMAALP.INCOME OR LI_ORG_CVRA_PCT <> T-SMAALP.CVRA_PCT
          THEN ASSIGN T-SMAALP.CvrA_amt = ROUND(T-SMAALP.CVRA_PCT * T-SMAALP.INCOME / 100,0).
          ELSE ASSIGN T-SMAALP.CvrA_amt = LI_ORG_CVRA_AMT.
    END.
    IF T-SMAALP.CVRB_PCT > 0 THEN DO:
        IF LI_ORG_INCOME <> T-SMAALP.INCOME OR LI_ORG_CVRB_PCT <> T-SMAALP.CVRB_PCT
           THEN ASSIGN T-SMAALP.CvrB_amt = ROUND(T-SMAALP.CVRB_PCT * T-SMAALP.INCOME / 100,0).
           ELSE ASSIGN T-SMAALP.CvrB_amt = LI_ORG_CVRB_AMT.
    END.
    IF T-SMAALP.CVRC_PCT > 0 THEN DO:
        IF LI_ORG_INCOME <> T-SMAALP.INCOME OR LI_ORG_CVRC_PCT <> T-SMAALP.CVRC_PCT
           THEN ASSIGN T-SMAALP.CvrC_amt = ROUND(T-SMAALP.CVRC_PCT * T-SMAALP.INCOME / 100,0).
           ELSE ASSIGN T-SMAALP.CvrC_amt = LI_ORG_CVRC_AMT.
    END.

    /*ASSIGN T-SMAALP.CvrA_amt = ROUND(T-SMAALP.CVRA_PCT * T-SMAALP.INCOME / 100,0)
           T-SMAALP.CvrB_amt = ROUND(T-SMAALP.CVRB_PCT * T-SMAALP.INCOME / 100,0)
           T-SMAALP.CvrC_amt = ROUND(T-SMAALP.CVRC_PCT * T-SMAALP.INCOME / 100,0).*/

    ASSIGN T-SMAALP.CvrA_var = (IF T-SMAALP.CvrA_var <> 0 THEN T-SMAALP.VARRATE ELSE 0)
           T-SMAALP.CvrB_var = (IF T-SMAALP.CvrB_var <> 0 THEN T-SMAALP.VARRATE ELSE 0)
           T-SMAALP.CvrC_var = (IF T-SMAALP.CvrC_var <> 0 THEN T-SMAALP.VARRATE ELSE 0)
           T-SMAALP.Acc_amt  = ROUND(T-SMAALP.CvrA_amt * T-SMAALP.Acc_pct / 100,0)
           T-SMAALP.War_amt  = ROUND(T-SMAALP.CvrA_amt * T-SMAALP.War_pct / 100,0)
           T-SMAALP.Acc_Var  = T-SMAALP.CvrA_var
           T-SMAALP.War_Var  = T-SMAALP.CvrA_var
           T-SMAALP.BSTFND   = (IF t-smaalp.Bst_amt > 0  THEN T-SMAALP.BSTFND ELSE "")
           T-SMAALP.Bst_var  = (IF T-SMAALP.BSTFND = ""  THEN 0 ELSE T-SMAALP.Bst_var)
           T-SMAALP.Bst_var  = (IF T-SMAALP.Bst_var <> 0 THEN T-SMAALP.VARRATE ELSE 0)
           T-SMAALP.SAR_Type = (IF T-SMAALP.SAR_Type = ? OR T-SMAALP.SAR_Type = "" THEN "M" ELSE T-SMAALP.SAR_Type) /*"M"*/ /*terry - was saved in program*/
           T-SMAALP.PayPrd   = T-SMAALP.CntrPrd
           T-SMAALP.Lstupd   = TODAY
           T-SMAALP.ACC_RATE = t-smaalp.CVR_ACC_RATE
           T-SMAALP.WAR_RATE = t-smaalp.CVR_WAR_RATE
           T-SMAALP.PTD_PCT_DTH = (IF T-SMAALP.CVR_DTHPTD <> "*" THEN T-SMAALP.PTD_PCT_DTH ELSE 0).

     /*********************** TO UPDATE OR CREATE ALPINS FOR 1ST INSURED & 2ND INSURED ********************/
     RUN lib\CMP-Age.p (T-ALPINS1.InsDob, T-POLCOM.Inception,T-SMAALP.AgeCompMthod,OUTPUT T-ALPINS1.InsAge).
     ASSIGN T-ALPINS1.InsAge   = MAX(T-ALPINS1.InsAge,1)
            T-ALPINS1.trmAge   = T-ALPINS1.InsAge + t-smaalp.cntrprd
            t-alpins1.PTD_SUBR = (IF T-SMAALP.CVR_DTHPTD <> "*" THEN t-alpins1.PTD_SUBR ELSE 0)
            t-alpins1.ACC_SUBR = (IF T-SMAALP.CVR_DTHACC THEN t-alpins1.ACC_SUBR ELSE 0)  
            t-alpins1.WAR_SUBR = (IF T-SMAALP.CVR_DTHWAR THEN t-alpins1.WAR_SUBR ELSE 0).

     IF AVAILABLE T-ALPINS2 AND T-ALPINS2.PIN > 0 THEN DO:
        RUN lib\CMP-Age.p (T-ALPINS2.InsDob, T-POLCOM.Inception,T-SMAALP.AgeCompMthod,OUTPUT T-ALPINS2.InsAge).
        ASSIGN T-ALPINS2.InsAge   = MAX(T-ALPINS2.InsAge,1)
               T-ALPINS2.trmAge = T-ALPINS2.InsAge + t-smaalp.cntrprd
               t-alpins2.PTD_SUBR = (IF T-SMAALP.CVR_DTHPTD <> "*" THEN t-alpins2.PTD_SUBR ELSE 0)
               t-alpins2.ACC_SUBR = (IF T-SMAALP.CVR_DTHACC THEN t-alpins2.ACC_SUBR ELSE 0)  
               t-alpins2.WAR_SUBR = (IF T-SMAALP.CVR_DTHWAR THEN t-alpins2.WAR_SUBR ELSE 0)
               .
    END.
    IF AVAILABLE T-ALPINS2 AND T-ALPINS2.PIN = 0 THEN DO:
        ASSIGN t-alpins2.DTH_SUBR     = 0
               t-alpins2.PTD_SUBR     = 0
               t-alpins2.ACC_SUBR     = 0
               t-alpins2.WAR_SUBR     = 0
               t-alpins2.ADD_SUBR     = 0
               t-alpins2.ADD_SUBRYR   = 0.

    END.
    /*********************** TO UPDATE OR CREATE ALPDPND*************************/
    FOR EACH t-alpdpnd:
        IF T-SMAALP.CvrC_amt = 0 THEN DO:
           DELETE t-alpdpnd.
           NEXT.
        END.
        ASSIGN T-ALPDPND.Dp_Schl_Term_Age = T-SMAALP.MAX_CHILD.
        IF T-SMAALP.CVRC_PCT > 0 THEN
           ASSIGN T-ALPDPND.Dp_Schooling = ROUND(((T-ALPDPND.Dp_CVRC_PCT / T-SMAALP.CVRC_PCT) * T-SMAALP.CvrC_amt),0).
        RUN lib\CMP-Age.p (T-ALPDPND.DP_DoBirth, T-POLCOM.Inception,T-SMAALP.AgeCompMthod,OUTPUT T-ALPDPND.DP_Age).
    END.

    /************************************ SAVE ON THE REAL TABLES*************************/
    RUN SAVE_2_REAL.
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.

RETURN "".

PROCEDURE SAVE_2_REAL:
    DEF VAR Lins1_found AS LOG  NO-UNDO.
    DEF VAR Lins2_found AS LOG  NO-UNDO.
    DEF VAR Lins3_found AS LOG  NO-UNDO.
    DEF VAR Li_wrk      AS INT  NO-UNDO.
    DEF VAR LC_msg      AS CHAR NO-UNDO.
    
    ASSIGN LC_msg = "".

    REAL-TABLES:
    DO TRANSACTION ON ERROR  UNDO REAL-TABLES, RETURN "ERROR while updating real tables"
                   ON ENDKEY UNDO REAL-TABLES, RETURN "ERROR while updating real tables"
                   ON QUIT   UNDO REAL-TABLES, RETURN "ERROR while updating real tables"
                   ON STOP   UNDO REAL-TABLES, RETURN "ERROR while updating real tables":
    
        /************ TO UPDATE POLCOM RECORD***************************/   
        FIND POLCOM WHERE POLCOM.POL_SERNO = T-POLCOM.POL_SERNO EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        IF NOT AVAILABLE POLCOM THEN DO:
            IF LOCKED POLCOM THEN DO:
               ASSIGN lc_msg = "Policy Record Is Locked, Please Try Again Later".
               UNDO REAL-TABLES, RETURN lc_msg.
            END.
            ELSE DO:
                ASSIGN lc_msg = "Policy Record Not Available".
                UNDO REAL-TABLES, RETURN lc_msg.
            END.
        END.
        BUFFER-COPY T-POLCOM TO POLCOM NO-ERROR.
        IF ERROR-STATUS:ERROR THEN DO:
           ASSIGN lc_msg = "Can Not Create POLCOM".
           UNDO REAL-TABLES, RETURN lc_msg.
        END.
        RELEASE POLCOM.
        
        /************ TO UPDATE SMAALP RECORD***************************/   
        FIND SMAALP WHERE SMAALP.POL_SERNO = T-SMAALP.POL_SERNO EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        IF NOT AVAILABLE SMAALP THEN DO:
           IF LOCKED SMAALP THEN DO:
              ASSIGN lc_msg = "Policy Subject Mater Assured Record Is Locked, Please Try Again Later".
              UNDO REAL-TABLES, RETURN lc_msg.
           END.
           CREATE SMAALP.
        END.
        /******************************************************************/
        IF T-SMAALP.GrpProduct = "" AND T-SMAALP.GrpPolicy = 0  THEN DO:
            ASSIGN T-SMAALP.Sales_SerNo = 0.
        END.        
        /******************************************************************/
        BUFFER-COPY T-SMAALP TO SMAALP NO-ERROR.
        

        IF ERROR-STATUS:ERROR THEN DO:
            UNDO REAL-TABLES, RETURN "Can Not Create SMAALP".
        END.
        RELEASE SMAALP.
        
        /************ TO UPDATE ALPINS RECORD***************************/   
        ASSIGN Lins1_found = FALSE
               Lins2_found = FALSE
               Lins3_found = FALSE.
        FOR EACH alpins WHERE ALPINS.Pol_SerNo = T-POLCOM.POL_SERNO:
            IF alpins.pin = T-ALPINS1.PIN THEN DO:
               BUFFER-COPY T-ALPINS1 TO ALPINS NO-ERROR.
               IF ERROR-STATUS:ERROR THEN DO:
                  UNDO REAL-TABLES, RETURN "Can Not Create ALPINS 1st Insured".
               END.
               ASSIGN Lins1_found = TRUE.
            END.
            ELSE IF AVAILABLE T-ALPINS2 AND T-ALPINS2.PIN > 0 AND alpins.pin = T-ALPINS2.PIN THEN DO:
                    BUFFER-COPY T-ALPINS2 TO ALPINS NO-ERROR.
                    IF ERROR-STATUS:ERROR THEN DO:
                       UNDO REAL-TABLES, RETURN "Can Not Create ALPINS 2nd Insured".
                    END.
                    ASSIGN Lins2_found = TRUE.
            END.
            ELSE IF AVAILABLE T-ALPINS3 AND T-ALPINS3.PIN > 0 AND ALPINS.PIN = T-ALPINS3.PIN THEN DO:
                    BUFFER-COPY T-ALPINS3 TO ALPINS NO-ERROR.
                    IF ERROR-STATUS:ERROR THEN DO:
                        UNDO REAL-TABLES, RETURN "Can Not Create ALPINS 3rd Insured".
                    END.
                    ASSIGN Lins3_found = TRUE.
            END.
            ELSE DO:
               DELETE ALPINS.
            END.
        END.              
        IF NOT Lins1_found THEN DO:
           CREATE alpins.
           BUFFER-COPY T-ALPINS1 TO ALPINS NO-ERROR.
           IF ERROR-STATUS:ERROR THEN DO:
              UNDO REAL-TABLES, RETURN "Can Not Create ALPINS 1st Insured".
           END.
        END.
        IF AVAILABLE T-ALPINS2 AND T-ALPINS2.PIN > 0 AND NOT Lins2_found THEN DO:
           CREATE alpins.
           BUFFER-COPY T-ALPINS2 TO ALPINS NO-ERROR.
           IF ERROR-STATUS:ERROR THEN DO:
              UNDO REAL-TABLES, RETURN "Can Not Create ALPINS 2nd Insured".
           END.
        END.              
        IF AVAILABLE T-ALPINS3 AND T-ALPINS3.PIN > 0 AND NOT Lins3_found THEN DO:
           CREATE ALPINS.
           BUFFER-COPY T-ALPINS3 TO ALPINS NO-ERROR.
           IF ERROR-STATUS:ERROR THEN DO:
              UNDO REAL-TABLES, RETURN "Can Not Create ALPINS 3rd Insured".
           END.
        END.
        
        FIND PERSONS WHERE PERSONS.PIN = T-ALPINS1.PIN EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        IF AVAILABLE PERSONS THEN ASSIGN PERSONS.PROF_CODE = T-ALPINS1.Prof_code.
        
        IF AVAILABLE T-ALPINS2 AND T-ALPINS2.PIN > 0 THEN DO:
           FIND PERSONS WHERE PERSONS.PIN = T-ALPINS2.PIN EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
           IF AVAILABLE PERSONS THEN ASSIGN PERSONS.PROF_CODE = T-ALPINS2.Prof_code.
        END.
        IF AVAILABLE T-ALPINS3 AND T-ALPINS3.PIN > 0 THEN DO:
           FIND PERSONS WHERE PERSONS.PIN = T-ALPINS3.PIN EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
           IF AVAILABLE PERSONS THEN ASSIGN PERSONS.PROF_CODE = T-ALPINS3.Prof_code.
        END.
        
        /************ TO UPDATE ALPDPND RECORDS ***************************/   
        FOR EACH T-ALPDPND:
            ASSIGN Li_wrk = T-ALPDPND.Dp_seq.
            FIND ALPDPND WHERE ALPDPND.Pol_SerNo = T-ALPDPND.Pol_SerNo 
                           AND ALPDPND.Dp_seq    = T-ALPDPND.Dp_seq
                           EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
            IF NOT AVAILABLE ALPDPND THEN DO:
               IF LOCKED ALPDPND THEN DO:
                  ASSIGN lc_msg = "Dependend Record Is Locked, Please Try Again Later".
                  UNDO REAL-TABLES, RETURN lc_msg.
               END.
               CREATE ALPDPND.
            END.
            BUFFER-COPY T-ALPDPND TO ALPDPND NO-ERROR.
            IF ERROR-STATUS:ERROR THEN DO:
               UNDO REAL-TABLES, RETURN "Can Not Create ALPDPND".
            END.
            RELEASE ALPDPND.
        END.
        FOR EACH ALPDPND WHERE ALPDPND.Pol_SerNo = T-POLCOM.POL_SERNO: 
            IF  ALPDPND.Dp_seq > Li_wrk THEN DO:
                DELETE alpdpnd.
            END.
        END.
        
        /*********************** TO UPDATE OR CREATE POLSPCL FOR BENEFICIARY *************************/
        FOR EACH POLSPCL WHERE POLSPCL.Pol_SerNo = T-POLCOM.Pol_SerNo 
                           AND INDEX("T,8", POLSPCL.RecType) > 0:
            ASSIGN POLSPCL.RecNo = 99.
        END.

        FIND FIRST T-POLSPCL WHERE T-POLSPCL.Pol_SerNo = T-POLCOM.Pol_SerNo
                               AND T-POLSPCL.RecType   = "8" 
                               AND T-POLSPCL.RecNo     = 1 NO-WAIT NO-ERROR.
        IF AVAILABLE T-POLSPCL THEN DO:
           FIND FIRST POLSPCL WHERE POLSPCL.Pol_SerNo = T-POLCOM.Pol_SerNo
                                AND POLSPCL.RecType   = "8" NO-WAIT NO-ERROR.
           IF NOT AVAILABLE POLSPCL THEN DO:
              IF LOCKED POLSPCL THEN DO:
                 ASSIGN lc_msg = "Beneficiary Record Is Locked, Please Try Again Later".
                 UNDO REAL-TABLES, RETURN lc_msg.
              END.
              CREATE POLSPCL.
           END.
           BUFFER-COPY T-POLSPCL TO POLSPCL NO-ERROR.
           IF ERROR-STATUS:ERROR THEN do:
              UNDO REAL-TABLES, RETURN "Can Not Create POLSPCL".
           END.
           RELEASE POLSPCL.
        END.
        IF  T-SMAALP.BenfType = "N" THEN DO:
            FIND FIRST T-POLSPCL WHERE T-POLSPCL.Pol_SerNo = T-POLCOM.Pol_SerNo
                                   AND T-POLSPCL.RecType   = "T" 
                                   AND T-POLSPCL.RecNo     = 1 NO-WAIT NO-ERROR.
            IF AVAILABLE T-POLSPCL THEN DO:
               FIND FIRST POLSPCL WHERE POLSPCL.Pol_SerNo = T-POLCOM.Pol_SerNo
                                    AND POLSPCL.RecType   = "T" NO-WAIT NO-ERROR.
               IF NOT AVAILABLE POLSPCL THEN DO:
                  IF LOCKED POLSPCL THEN DO:
                     ASSIGN lc_msg = "Beneficiary Record Is Locked, Please Try Again Later".
                     UNDO REAL-TABLES, RETURN lc_msg.
                  END.
                  CREATE POLSPCL.
               END.
               BUFFER-COPY T-POLSPCL TO POLSPCL NO-ERROR.
               IF ERROR-STATUS:ERROR THEN do:
                  UNDO REAL-TABLES, RETURN "Can Not Create POLSPCL".
               END.
               RELEASE POLSPCL.
            END.
        END.
        FOR EACH POLSPCL WHERE POLSPCL.Pol_SerNo = T-POLCOM.Pol_SerNo 
                           AND INDEX("T,8", POLSPCL.RecType) > 0:
            IF POLSPCL.RecNo = 99 THEN DELETE POLSPCL.
        END.
        
        /*********************** TO UPDATE OR CREATE ALPINSCVR  *************************/
        FOR EACH ALPINSCVR WHERE ALPINSCVR.Pol_SerNo = T-POLCOM.Pol_SerNo:
            ASSIGN alpinscvr.CVROPTION = alpinscvr.CVROPTION + ",Not-used".
        END.
        
        /******** for death ***************/
        RUN CREATE_INSCVR({&DEATH_CVR_CODE} , T-ALPINS1.PIN , T-SMAALP.CvrA_amt, T-STRALP.DeathCoverCode,0,
                          T-ALPINS1.ADD_SUBR,T-ALPINS1.ADD_SUBRYR,T-ALPINS1.DTH_SUBR).
        IF RETURN-VALUE <> "" THEN DO:
           UNDO REAL-TABLES, RETURN RETURN-VALUE.
        END.
        IF AVAILABLE t-alpins2 AND t-alpins2.pin > 0 THEN DO:
            RUN CREATE_INSCVR({&DEATH_CVR_CODE} , T-ALPINS2.PIN , T-SMAALP.CvrA_amt, T-STRALP.DeathCoverCode,0,
                              T-ALPINS2.ADD_SUBR,T-ALPINS2.ADD_SUBRYR,T-ALPINS2.DTH_SUBR).
            IF RETURN-VALUE <> "" THEN DO:
               UNDO REAL-TABLES, RETURN RETURN-VALUE.
            END.
        END.
        /* TREMPLIN COVERS FOR DEATH*/
        IF AVAILABLE T-ALPINS3 AND T-ALPINS3.PIN > 0 THEN DO:       
            RUN CREATE_INSCVR({&DEATH_CVR_CODE} , T-ALPINS3.PIN , T-ALPINS3.TRMP_SIAmt, T-STRALP.TrmpDeathCoverCode,0,
                              T-ALPINS3.ADD_SUBR,T-ALPINS3.ADD_SUBRYR,T-ALPINS3.DTH_SUBR).
            IF RETURN-VALUE <> "" THEN DO:
               UNDO REAL-TABLES, RETURN RETURN-VALUE.
            END.
        END.

        /******** for PTD ***************/
        ASSIGN Lins1_found = (T-SMAALP.CVR_DTHPTD <> "*").
        IF NOT T-SMAALP.PLAMD AND T-ALPINS1.INSAGE > T-STRALP.DisabilityMaxEntryAge 
           THEN ASSIGN Lins1_found = FALSE.
        IF T-SMAALP.PLAMD AND T-ALPINS1.INSAGE > T-STRALP.DisabilityMaxTermAge 
           THEN ASSIGN Lins1_found = FALSE.
        
        IF  Lins1_found THEN DO:
            RUN CREATE_INSCVR({&PTD_CVR_CODE} , T-ALPINS1.PIN , T-SMAALP.CvrA_amt, T-SMAALP.CVR_DTHPTD,0,
                              0,0,T-ALPINS1.PTD_SUBR).
            IF RETURN-VALUE <> "" THEN DO:
               UNDO REAL-TABLES, RETURN RETURN-VALUE.
            END.
        END.
        
        ASSIGN Lins2_found = FALSE.
        IF AVAILABLE t-alpins2 AND t-alpins2.pin > 0 THEN DO:
            ASSIGN Lins2_found = (T-SMAALP.CVR_DTHPTD <> "*").
            IF NOT T-SMAALP.PLAMD AND T-ALPINS2.INSAGE > T-STRALP.DisabilityMaxEntryAge 
               THEN ASSIGN Lins2_found = FALSE.
            IF T-SMAALP.PLAMD AND T-ALPINS2.INSAGE > T-STRALP.DisabilityMaxTermAge 
               THEN ASSIGN Lins2_found = FALSE.
        END.

        IF  Lins2_found THEN DO:
            RUN CREATE_INSCVR({&PTD_CVR_CODE} , T-ALPINS2.PIN , T-SMAALP.CvrA_amt, T-SMAALP.CVR_DTHPTD,0,
                              0,0,T-ALPINS2.PTD_SUBR).
            IF RETURN-VALUE <> "" THEN DO:
               UNDO REAL-TABLES, RETURN RETURN-VALUE.
            END.
        END.

        /* TREMPLIN COVER FOR PTD*/           
        ASSIGN Lins3_found = FALSE.         
        IF AVAILABLE T-ALPINS3 AND T-ALPINS3.PIN > 0 THEN DO:
            ASSIGN Lins3_found = (T-ALPINS3.TRMP_CVRDTHPTD <> "*" AND trim(T-ALPINS3.TRMP_CVRDTHPTD) <> "" ).
            IF NOT T-SMAALP.PLAMD AND T-ALPINS3.INSAGE > T-STRALP.TrmpMaxTrmPTDAge
               THEN ASSIGN Lins3_found = FALSE.
            IF T-SMAALP.PLAMD AND T-ALPINS3.INSAGE > T-STRALP.TrmpMaxTrmPTDAge
               THEN ASSIGN Lins3_found = FALSE.
        END.
        IF  Lins3_found THEN DO: 
            RUN CREATE_INSCVR({&PTD_CVR_CODE} , T-ALPINS3.PIN , T-ALPINS3.TRMP_SIAmt, T-ALPINS3.TRMP_CVRDTHPTD,0,
                              0,0,T-ALPINS3.PTD_SUBR).
            IF RETURN-VALUE <> "" THEN DO:
               UNDO REAL-TABLES, RETURN RETURN-VALUE.
            END.
        END.

        /******** for ACC ***************/
        ASSIGN Lins1_found = (T-SMAALP.CVR_DTHACC).
        IF NOT T-SMAALP.PLAMD AND T-ALPINS1.INSAGE > T-STRALP.AccdMaxEntryAge 
           THEN ASSIGN Lins1_found = FALSE.
        IF T-SMAALP.PLAMD AND T-ALPINS1.INSAGE > T-STRALP.AccdMaxTermAge 
           THEN ASSIGN Lins1_found = FALSE.

        IF  Lins1_found THEN DO:
            ASSIGN LC_msg = T-STRALP.AccDeath + (IF T-SMAALP.CVR_PTDACC <> "*" THEN ("," + T-SMAALP.CVR_PTDACC) ELSE "")
                   Li_wrk = ROUND((T-SMAALP.CvrA_amt  * T-SMAALP.Acc_pct)  / 100,0).
            RUN CREATE_INSCVR({&ACC_CVR_CODE} , T-ALPINS1.PIN , Li_wrk, LC_msg,t-smaalp.CVR_ACC_RATE,0,0,T-ALPINS1.ACC_SUBR).
            IF RETURN-VALUE <> "" THEN DO:
               UNDO REAL-TABLES, RETURN RETURN-VALUE.
            END.
            ASSIGN LC_MSG = "".
        END.
        
        ASSIGN Lins2_found = FALSE.
        IF AVAILABLE t-alpins2 AND t-alpins2.pin > 0 THEN DO:
            ASSIGN Lins2_found = (T-SMAALP.CVR_DTHACC).
            IF NOT T-SMAALP.PLAMD AND T-ALPINS2.INSAGE > T-STRALP.AccdMaxEntryAge 
               THEN ASSIGN Lins2_found = FALSE.
            IF T-SMAALP.PLAMD AND T-ALPINS2.INSAGE > T-STRALP.AccdMaxTermAge 
               THEN ASSIGN Lins2_found = FALSE.
        END.

        IF  Lins2_found THEN DO:
            ASSIGN LC_msg = T-STRALP.AccDeath + (IF T-SMAALP.CVR_PTDACC <> "*" THEN ("," + T-SMAALP.CVR_PTDACC) ELSE "")
                   Li_wrk = ROUND((T-SMAALP.CvrA_amt  * T-SMAALP.Acc_pct)  / 100,0).
            RUN CREATE_INSCVR({&ACC_CVR_CODE} , T-ALPINS2.PIN , Li_wrk, LC_msg,t-smaalp.CVR_ACC_RATE,0,0,T-ALPINS2.ACC_SUBR).
            IF RETURN-VALUE <> "" THEN DO:
               UNDO REAL-TABLES, RETURN RETURN-VALUE.
            END.
            ASSIGN LC_MSG = "".
        END.

        /******** for WAR ***************/
        ASSIGN Lins1_found = (T-SMAALP.CVR_DTHWAR).
        IF NOT T-SMAALP.PLAMD AND T-ALPINS1.INSAGE > T-STRALP.WarMaxEntryAge 
           THEN ASSIGN Lins1_found = FALSE.
        IF T-SMAALP.PLAMD AND T-ALPINS1.INSAGE > T-STRALP.WarMaxTermAge 
           THEN ASSIGN Lins1_found = FALSE.
        IF  Lins1_found THEN DO:
            ASSIGN LC_msg = T-STRALP.WARDeath + (IF T-SMAALP.CVR_PTDWAR <> "*" THEN ("," + T-SMAALP.CVR_PTDWAR) ELSE "")
                   Li_wrk = ROUND((T-SMAALP.CvrA_amt  * T-SMAALP.War_pct)  / 100,0).
            RUN CREATE_INSCVR({&WAR_CVR_CODE} , T-ALPINS1.PIN , Li_wrk, LC_msg,t-smaalp.CVR_WAR_RATE,0,0,T-ALPINS1.WAR_SUBR).
            IF RETURN-VALUE <> "" THEN DO:
               UNDO REAL-TABLES, RETURN RETURN-VALUE.
            END.
            ASSIGN LC_MSG = "".
        END.
        
        ASSIGN Lins2_found = FALSE.
        IF AVAILABLE t-alpins2 AND t-alpins2.pin > 0 THEN DO:
            ASSIGN Lins2_found = (T-SMAALP.CVR_DTHWAR).
            IF NOT T-SMAALP.PLAMD AND T-ALPINS2.INSAGE > T-STRALP.WarMaxEntryAge 
               THEN ASSIGN Lins2_found = FALSE.
            IF T-SMAALP.PLAMD AND T-ALPINS2.INSAGE > T-STRALP.WarMaxTermAge 
               THEN ASSIGN Lins2_found = FALSE.
        END.
        IF  Lins2_found THEN DO:
            ASSIGN LC_msg = T-STRALP.WarDeath + (IF T-SMAALP.CVR_PTDWAR <> "*" THEN ("," + T-SMAALP.CVR_PTDWAR) ELSE "")
                   Li_wrk = ROUND((T-SMAALP.CvrA_amt  * T-SMAALP.WAR_pct)  / 100,0).
            RUN CREATE_INSCVR({&WAR_CVR_CODE} , T-ALPINS2.PIN , Li_wrk, LC_msg,t-smaalp.CVR_WAR_RATE,0,0,T-ALPINS2.WAR_SUBR).
            IF RETURN-VALUE <> "" THEN DO:
               UNDO REAL-TABLES, RETURN RETURN-VALUE.
            END.
            ASSIGN LC_MSG = "".
        END.
        FOR EACH ALPINSCVR WHERE ALPINSCVR.Pol_SerNo = T-POLCOM.Pol_SerNo:
            IF LOOKUP("Not-used",alpinscvr.CVROPTION) > 0 THEN DELETE ALPINSCVR.
        END.
    END.
    
END PROCEDURE.

PROCEDURE CREATE_INSCVR:
    DEFINE INPUT PARAMETER PC_MAINCOVER AS CHAR     NO-UNDO.
    DEFINE INPUT PARAMETER PI_PIN       AS INT      NO-UNDO.
    DEFINE INPUT PARAMETER PD_SI        AS DEC      NO-UNDO.
    DEFINE INPUT PARAMETER PC_COVER     AS CHAR     NO-UNDO.
    DEFINE INPUT PARAMETER PD_RATE      AS DEC      NO-UNDO.
    DEFINE INPUT PARAMETER PD_ADDSUB    AS DEC      NO-UNDO.
    DEFINE INPUT PARAMETER PI_ADDSUBYR  AS INT      NO-UNDO.  
    DEFINE INPUT PARAMETER PD_SUB       AS DEC      NO-UNDO.

    DEF VAR I   AS INT      NO-UNDO.
    INSCVR-TABLES:
    DO TRANSACTION ON ERROR  UNDO INSCVR-TABLES, RETURN "ERROR while updating real tables"
                   ON ENDKEY UNDO INSCVR-TABLES, RETURN "ERROR while updating real tables"
                   ON QUIT   UNDO INSCVR-TABLES, RETURN "ERROR while updating real tables"
                   ON STOP   UNDO INSCVR-TABLES, RETURN "ERROR while updating real tables":
        
        FIND ALPINSCVR WHERE ALPINSCVR.Pol_SerNo = T-POLCOM.Pol_SerNo
                         AND ALPINSCVR.PIN       = PI_PIN 
                         AND ALPINSCVR.COVER     = PC_MAINCOVER
                         NO-WAIT NO-ERROR.
        IF NOT AVAILABLE ALPINSCVR THEN DO:
           IF LOCKED ALPINSCVR THEN DO:
              UNDO INSCVR-TABLES, RETURN "Insured cover Record Is Locked, Please Try Again Later".
           END.
           CREATE ALPINSCVR.
           ASSIGN ALPINSCVR.Pol_SerNo = T-POLCOM.Pol_SerNo
                  ALPINSCVR.PIN       = PI_PIN 
                  ALPINSCVR.COVER     = PC_MAINCOVER.
        END.
        ASSIGN alpinscvr.CVROPTION  = PC_COVER
               alpinscvr.SI_Amt     = PD_SI
               alpinscvr.CvrRate    = PD_RATE
               alpinscvr.SumAtRisk  = alpinscvr.SI_Amt
               alpinscvr.Add_Subr   = PD_ADDSUB
               alpinscvr.Add_Subryr = PI_ADDSUBYR
               alpinscvr.CvrSubr    = PD_SUB
               .
        /*MESSAGE ALPINSCVR.COVER ALPINSCVR.CvrOpt ALPINSCVR.PIN alpinscvr.SI_Amt SKIP PD_SI PC_Cover.*/
    END.

END PROCEDURE.



