/*
     File: insur\groups\MedCards.p
  Purpose: Batch printing of the group medical cards
*/
  
&SCOPED-DEFINE DOCUMENTS-DIR "_DOCUMENTS-DIR"

DEF INPUT PARAMETER PI_BordNo   AS INT NO-UNDO.

DEFINE BUFFER     GRP_Name   FOR PERSONS.
DEFINE TEMP-TABLE T-GRPDET            NO-UNDO LIKE GRPBRDET.
DEFINE VAR        LC_FilesLoc AS Char NO-UNDO.

DEFINE STREAM X-STREAM.

FIND GRPBRD WHERE GRPBRD.BordNo = PI_BordNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE GRPBRD THEN DO:
   MESSAGE "Could Not Find Group Bordereau no." PI_BordNo SKIP(1)
      VIEW-AS ALERT-BOX ERROR.
   RETURN "ERROR".
END.
RUN lib\GetParam.p ("_SYSTEM.INI",{&DOCUMENTS-DIR},OUTPUT LC_FilesLoc).
ASSIGN LC_FilesLoc = LC_FilesLoc + "\GROUP\BORD\".
IF SEARCH(LC_FilesLoc + GRPBRD.OSFilename) = ? THEN DO:
   MESSAGE "Could Not Find File:"  (LC_FilesLoc + GRPBRD.OSFilename) SKIP
           "of Group Bordereau no." PI_BordNo SKIP(1)
      VIEW-AS ALERT-BOX ERROR.
   RETURN "ERROR".
END.

INPUT STREAM X-STREAM FROM VALUE(LC_FilesLoc + GRPBRD.OSFilename).
REPEAT:
    CREATE T-GRPDET.
    IMPORT STREAM X-STREAM T-GRPDET.
END.
INPUT STREAM X-STREAM CLOSE.

OUTPUT STREAM X-STREAM TO VALUE(LC_FilesLoc + entry(1,GRPBRD.OSFilename,".") + ".CRD").
EXPORT STREAM X-STREAM DELIMITER "," 
       "PolicyHolder"
       "Insured"
       "InsDOB"
       "Expiry"
       "PolicyNb"
       "Option"
       "PIN"
       "Certificate".
       
FOR EACH Groups WHERE Groups.GRP_SERNO = GRPBRD.Grp_SerNo NO-LOCK,
    EACH GRP_Name OF Groups NO-LOCK:
    FOR EACH T-GRPDET NO-LOCK,
        EACH GrpMbr WHERE GrpMbr.Grp_Serno  = Groups.grp_Serno 
                      AND GrpMbr.Grp_CertNo = T-GRPDET.Grp_CertNo NO-LOCK, 
        EACH GrpPol WHERE GrpPol.Grp_Serial = GRPMBR.Grp_Serial NO-LOCK,              
        EACH GrpBnf WHERE GrpBnf.Grp_Serial = GRPMBR.Grp_Serial 
                      AND GRPBNF.Major_Benefit = "6" NO-LOCK,
        EACH GrpKtg WHERE GrpKtg.Grp_SerNo = Groups.grp_serno 
                      AND GrpKtg.Grp_Ktg   = GrpMbr.Grp_Ktg NO-LOCK:
        FOR EACH MSmaDep WHERE MSmaDep.Product   = "_GR" 
                           AND MSmaDep.Policy_No = groups.grp_serno 
                           AND MSMADEP.CertNo    = GRPMBR.Grp_CertNo
                           AND MSMADEP.RecType   = "0"  NO-LOCK,
            EACH PerSons OF MSmaDep no-lock:
            EXPORT STREAM X-STREAM DELIMITER "," 
                    TRIM(GRP_Name.FirstName + " " + GRP_Name.Father + " " + GRP_Name.Family) 
                    (IF LENGTH(PERSONS.FirstName + " " + TRIM(PERSONS.Father + " " + PERSONS.Family)) < 50 THEN  
                        PERSONS.FirstName + " " + TRIM(PERSONS.Father + " " + PERSONS.Family) ELSE
                        PERSONS.FirstName + " " + PERSONS.Family)
                    (IF PERSONS.DOB_Day > 0 THEN trim(STRING(PERSONS.DOB_Day  ,">9")) + "/" +
                                                 trim(STRING(PERSONS.DOB_Month,">9")) + "/" +
                                                 STRING(PERSONS.DOB_Year,">>>9")
                                            ELSE STRING(PERSONS.DOB_Year,">>>9"))
                    STRING(GRPPOL.Expiry, "99/99/9999")
                    GRPBNF.Product + "/" + TRIM(STRING(GRPBNF.Policy_No,">>>>>>>>9"))
                    GRPKTG.Ktg_Desc
                    TRIM(STRING(MSMADEP.Pin,">>>>>>>9")) 
                    TRIM(STRING(MSMADEP.CertNo,">>>>>9")) + (IF MSMADEP.Dep_no > 0 THEN "-" + TRIM(STRING(MSMADEP.Dep_no,">>>9")) ELSE "").              
        END.
    END.
END.

OUTPUT STREAM X-STREAM CLOSE.

RETURN "".
