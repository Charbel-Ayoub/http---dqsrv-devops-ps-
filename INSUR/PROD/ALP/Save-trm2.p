/*
   SAVE Kun1 kynetic products
*/

DEF SHARED TEMP-TABLE T-POLCOM    NO-UNDO LIKE POLCOM.
DEF SHARED TEMP-TABLE T-POLSPCL   NO-UNDO LIKE POLSPCL.
DEF SHARED TEMP-TABLE T-ALPDPND   NO-UNDO LIKE ALPDPND.
DEF SHARED TEMP-TABLE T-ALPTRM    NO-UNDO LIKE ALPTRM .

{INSUR\PROD\ALP\kyn-prfnd.i}
{INSUR\PROD\ALP\kyn-smaalp.i}
{INSUR\PROD\ALP\kyn-alpins1.i}
{INSUR\PROD\ALP\kyn-alpins2.i}
{INSUR\PROD\ALPSTR.I "SHARED"}
{INSUR\PROD\ALP\KYNCVRS.I}
{INCL\SYSVAR.I}
{incl\GetProg.i}

DEF VAR lFleetPrd   AS CHAR NO-UNDO.
DEF VAR lFleetSeq   AS INT  NO-UNDO.
DEF VAR Li_Work     AS INT  NO-UNDO.
DEF VAR Li          AS INT  NO-UNDO.
DEF VAR Ld_Work     AS dec  NO-UNDO.
DEF VAR LD_PRVANV   AS DATE NO-UNDO.
DEF VAR LD_endincp  AS DATE NO-UNDO.
DEF VAR LD_NXTprm   AS DATE NO-UNDO.

    FIND FIRST T-POLCOM NO-WAIT NO-ERROR.
    FIND FIRST T-SMAALP NO-WAIT NO-ERROR.
    FIND FIRST T-ALPINS1 NO-WAIT NO-ERROR.
    FIND FIRST T-ALPINS2 NO-WAIT NO-ERROR.
    FIND FIRST T-STRALP NO-LOCK NO-ERROR.
    FIND FIRST T-ALPTRM NO-LOCK NO-ERROR.

    ASSIGN lFleetPrd = t-smaalp.Fleet_Main
           lFleetSeq = t-smaalp.Fleet_Strno.

    /************ TO UPDATE POLCOM RECORD***************************/
    ASSIGN T-POLCOM.InsPin = T-ALPINS1.PIN
           T-POLCOM.STR_NO = t-smaalp.Fleet_Strno
           t-polcom.spc_com = TRUE
           T-POLCOM.Nbr_Risks = 1
           T-POLCOM.Nbr_Covers = 1
           LD_PRVANV = T-POLCOM.FIRSTINCEPTION
           LD_endincp = (IF t-smaalp.plamd THEN t-polcom.endinception ELSE T-POLCOM.INCEPTION)
           Li = 0
           Li_Work = MAX(INDEX("M Q  H     Y",T-polcom.pay_frq),1).

    DO WHILE LD_PRVANV < LD_endincp: /*T-POLCOM.INCEPTION:*/
       ASSIGN Li = Li + 1
              LD_PRVANV = T-POLCOM.FIRSTINCEPTION.
       RUN LIB\ADDMTH.P(INPUT-OUTPUT LD_PRVANV, (Li * 12)).
    END.

    IF LD_PRVANV > LD_endincp /*T-POLCOM.INCEPTION*/ AND Li > 0 THEN DO:
        ASSIGN Li = Li - 1
               LD_PRVANV = T-POLCOM.FIRSTINCEPTION.
        RUN LIB\ADDMTH.P(INPUT-OUTPUT LD_PRVANV, (Li * 12)).
    END.
    
   /* ASSIGN T-POLCOM.EXPIRY = LD_PRVANV.
    RUN LIB\ADDMTH.P(INPUT-OUTPUT T-POLCOM.EXPIRY, (T-SMAALP.CNTRPRD * 12)).

    ASSIGN T-POLCOM.Next_Premium = LD_PRVANV.

    DO WHILE T-POLCOM.Next_Premium <= LD_endincp /*T-POLCOM.INCEPTION*/ :
       RUN LIB\ADDMTH.P(INPUT-OUTPUT T-POLCOM.Next_Premium, Li_work).
    END.*/

    /******** NEW ************/
    ASSIGN T-POLCOM.EXPIRY       = T-POLCOM.FIRSTINCEPTION.
    RUN LIB\ADDMTH.P(INPUT-OUTPUT T-POLCOM.EXPIRY, ((T-SMAALP.CntrPrd + T-SMAALP.POL_YEAR - 1) * 12)).
    ASSIGN Li_Work      = MAX(INDEX("M Q  H     Y",T-polcom.pay_frq),1)
           LD_endincp   = (IF t-smaalp.plamd THEN t-polcom.endinception ELSE T-POLCOM.INCEPTION)
           LD_NXTprm    = T-POLCOM.EXPIRY
           Li           = TRUNCATE(((T-SMAALP.CntrPrd - 1) * 12) / Li_Work,0).
    repeat:
       RUN LIB\SUBMTH.P(INPUT-OUTPUT LD_NXTprm, (Li * li_work)).
       IF LD_NXTprm <= LD_endincp THEN LEAVE.
       ASSIGN LD_NXTprm = T-POLCOM.EXPIRY
              Li        = Li + 1.
    END.
    ASSIGN Li = Li - 1
           LD_NXTprm = T-POLCOM.EXPIRY.
    RUN LIB\SUBMTH.P(INPUT-OUTPUT LD_NXTprm, (Li * li_work)).
    ASSIGN T-POLCOM.Next_Premium = LD_NXTprm.
    /*************************/
    


    IF T-STRALP.JointLife AND AVAILABLE T-ALPINS2 AND T-ALPINS2.PIN > 0 THEN ASSIGN T-POLCOM.Nbr_Risks = 2.
    IF t-smaalp.acc_amt > 0 THEN ASSIGN T-POLCOM.Nbr_Covers = T-POLCOM.Nbr_Covers + 1.
    IF t-smaalp.war_amt > 0 THEN ASSIGN T-POLCOM.Nbr_Covers = T-POLCOM.Nbr_Covers + 1.
    IF T-SMAALP.CVR_DTHPTD <> "*" THEN ASSIGN T-POLCOM.Nbr_Covers = T-POLCOM.Nbr_Covers + 1.
    IF T-POLCOM.Nbr_Risks = 1 THEN ASSIGN T-POLCOM.Fac_Share2 = 0.

    /**************** TO CREATE OR UPDATE SMAALP RECORD***************************************/
    ASSIGN T-smaalp.cvrb_pct  = 0
           T-SMAALP.CvrB_amt  = 0
           T-SMAALP.CvrB_var  = 0
           T-SMAALP.CVRB_MTH  = 0
           t-smaalp.cvrC_pct  = 0
           T-SMAALP.CvrC_amt  = 0
           T-SMAALP.CvrC_var  = 0
           T-SMAALP.MAX_CHILD = 0.

    ASSIGN T-SMAALP.BSTFND   = ""
           T-SMAALP.Bst_var  = 0
           T-SMAALP.SAR_Type = "M"
           T-SMAALP.Lstupd   = TODAY
           T-SMAALP.ACC_RATE = t-smaalp.CVR_ACC_RATE
           T-SMAALP.WAR_RATE = t-smaalp.CVR_WAR_RATE
           T-SMAALP.PTD_PCT_DTH = (IF T-SMAALP.CVR_DTHPTD <> "*" THEN T-SMAALP.PTD_PCT_DTH ELSE 0)
           T-SMAALP.CvrE_var = 0
           T-SMAALP.CvrE_amt = 0.


    /*********************** TO UPDATE OR CREATE ALPINS FOR 1ST INSURED & 2ND INSURED ********************/
     RUN lib\CMP-Age.p (T-ALPINS1.InsDob, LD_PRVANV,T-SMAALP.AgeCompMthod,OUTPUT T-ALPINS1.InsAge).
     ASSIGN T-ALPINS1.InsAge   = MAX(T-ALPINS1.InsAge,1)
            T-ALPINS1.trmAge   = T-ALPINS1.InsAge + t-smaalp.cntrprd
            t-alpins1.PTD_SUBR = (IF T-SMAALP.CVR_DTHPTD <> "*" THEN t-alpins1.PTD_SUBR ELSE 0)
            t-alpins1.ACC_SUBR = (IF T-SMAALP.CVR_DTHACC THEN t-alpins1.ACC_SUBR ELSE 0)  
            t-alpins1.WAR_SUBR = (IF T-SMAALP.CVR_DTHWAR THEN t-alpins1.WAR_SUBR ELSE 0).

     IF AVAILABLE T-ALPINS2 AND T-ALPINS2.PIN > 0 THEN DO:
        RUN lib\CMP-Age.p (T-ALPINS2.InsDob, LD_PRVANV,T-SMAALP.AgeCompMthod,OUTPUT T-ALPINS2.InsAge).
        ASSIGN T-ALPINS2.InsAge   = MAX(T-ALPINS2.InsAge,1)
               T-ALPINS2.trmAge    = T-ALPINS2.InsAge + t-smaalp.cntrprd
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

    /************************************ SAVE ON THE REAL TABLES*************************/
    RUN SAVE_2_REAL.
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    
RETURN "".

PROCEDURE SAVE_2_REAL:
    DEF VAR Lins1_found AS LOG  NO-UNDO.
    DEF VAR Lins2_found AS LOG  NO-UNDO.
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
        BUFFER-COPY T-SMAALP TO SMAALP NO-ERROR.
        IF ERROR-STATUS:ERROR THEN DO:
            UNDO REAL-TABLES, RETURN "Can Not Create SMAALP".
        END.
        /*RELEASE SMAALP.*/
        
        /************ TO UPDATE ALPINS RECORD***************************/   
        ASSIGN Lins1_found = FALSE
               Lins2_found = FALSE.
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
        
        FIND PERSONS WHERE PERSONS.PIN = T-ALPINS1.PIN EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        IF AVAILABLE PERSONS THEN ASSIGN PERSONS.PROF_CODE = T-ALPINS1.Prof_code.
        
        IF AVAILABLE T-ALPINS2 AND T-ALPINS2.PIN > 0 THEN DO:
           FIND PERSONS WHERE PERSONS.PIN = T-ALPINS2.PIN EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
           IF AVAILABLE PERSONS THEN ASSIGN PERSONS.PROF_CODE = T-ALPINS2.Prof_code.
        END.
        /************ TO UPDATE ALPTRM RECORDS ***************************/   
        FIND ALPTRM WHERE ALPTRM.POL_SERNO = T-ALPTRM.POL_SERNO EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        IF NOT AVAILABLE ALPTRM THEN DO:
            CREATE ALPTRM.
        END.
        ASSIGN ALPTRM.POL_SERNO = T-ALPTRM.POL_SERNO
               ALPTRM.TRM_param = T-ALPTRM.TRM_param.

        /************ TO UPDATE ALPDPND RECORDS ***************************/   
        /*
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
        
        RUN insur\prod\alp\cmpcvre.p(smaalp.pol_serno,SMAALP.CvrC_var,t-stralp.DiscRate,SMAALP.CntrPrd,OUTPUT SMAALP.Ann_Cumul,OUTPUT SMAALP.CvrE_amt).
        ASSIGN t-SMAALP.Ann_Cumul = SMAALP.Ann_Cumul
               T-SMAALP.CvrE_amt  = SMAALP.CvrE_amt.
        */       
        RELEASE SMAALP.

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
        
        /*********************** TO UPDATE OR CREATE ALPINSCVR AND POLATM *************************/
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
        
        /******** for ACC ***************/
        ASSIGN Lins1_found = (T-SMAALP.CVR_DTHACC).
        IF NOT T-SMAALP.PLAMD AND T-ALPINS1.INSAGE > T-STRALP.AccdMaxEntryAge 
           THEN ASSIGN Lins1_found = FALSE.
        IF T-SMAALP.PLAMD AND T-ALPINS1.INSAGE > T-STRALP.AccdMaxTermAge 
           THEN ASSIGN Lins1_found = FALSE.

        IF  Lins1_found THEN DO:
            ASSIGN LC_msg = T-STRALP.AccDeath + (IF T-SMAALP.CVR_PTDACC <> "*" THEN ("," + T-SMAALP.CVR_PTDACC) ELSE "")
                   Li_wrk = T-SMAALP.ACC_amt.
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
                   Li_wrk = T-SMAALP.ACC_amt.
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
                   Li_wrk = T-SMAALP.war_amt.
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
                   Li_wrk = T-SMAALP.war_amt.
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
    END.

END PROCEDURE.
