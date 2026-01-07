/*   File: util\CleanDbl.p
  Purpose: Clean a DOUBLE PIN Replacing it by another one.
*/
DEF INPUT  PARAMETER PI_OrgPIN    AS INT     NO-UNDO.
DEF INPUT  PARAMETER PI_NewPIN    AS INT     NO-UNDO.
DEF OUTPUT PARAMETER PL_Done      AS LOG     NO-UNDO.
{incl\sysvar.i}

DEF VAR LC_OrgAdrList   AS CHAR NO-UNDO.        /* Addresses */
DEF VAR LC_OrgAccList   AS CHAR NO-UNDO.        /* Accounts */
DEF VAR LC_OrgCCList    AS CHAR NO-UNDO.        /* Credit Cards */
DEF VAR LC_NewAdrList   AS CHAR NO-UNDO.        /* Addresses */
DEF VAR LC_NewAccList   AS CHAR NO-UNDO.        /* Accounts */
DEF VAR LC_NewCCList    AS CHAR NO-UNDO.        /* Credit Cards */
DEF VAR LI_Year         AS INT  NO-UNDO.        /* 1st Fiscal Year in DB */
DEF VAR LI_FUNDBALYear  AS INT  NO-UNDO.        /* 1st Fiscal Year in DB for FUNDBAL*/
DEF VAR LC_Year         AS CHAR NO-UNDO.
DEF VAR LI_Next         AS INT  NO-UNDO.
DEF VAR i               AS INT  NO-UNDO.
DEF VAR LI_Nbr          AS INT  NO-UNDO.
DEF VAR LI_SerNo        AS INT  NO-UNDO.
DEF VAR LI_Old          AS INT  NO-UNDO.
DEF VAR LI_Ctr          AS INT  NO-UNDO.
DEF VAR LC_Msg          AS CHAR FORMAT "X(120)" NO-UNDO.
DEF VAR LC_OldName      AS CHAR NO-UNDO.
DEF VAR LC_NewName      AS CHAR NO-UNDO.
DEF VAR cToken          AS CHAR NO-UNDO.
DEF VAR cEntry          AS CHAR NO-UNDO.
DEF VAR cFrom           AS CHAR NO-UNDO.
DEF VAR cTo             AS CHAR NO-UNDO.
DEF VAR LI_GSUBFYL      AS INT  NO-UNDO.
DEF VAR LL_Debug        AS LOG  NO-UNDO.
DEF VAR cReqBy          AS CHAR NO-UNDO.

DEF BUFFER B-GRPMBSI FOR GRPMBSI.
DEF BUFFER B-CESSION FOR CESSION.

DEF SHARED STREAM DblStream.
   
ASSIGN  PL_Done       = no
        LC_OrgAdrList = ""
        LC_OrgAccList = ""
        LC_OrgCCList  = ""
        LC_NewAdrList = ""
        LC_NewAccList = ""
        LC_NewCCList  = ""
        LL_Debug = NO.                   /* Set to No for REAL MODE */

/* Get First Fiscal Year in Database */
FIND FIRST GLDOCHDR NO-LOCK NO-ERROR.
IF NOT AVAILABLE GLDOCHDR THEN LI_Year = YEAR(TODAY).
                          ELSE LI_Year = INTEGER(GLDOCHDR.Fiscal_Year).

FIND FIRST FUNDBAL NO-LOCK NO-ERROR.
IF NOT AVAILABLE FUNDBAL THEN LI_FUNDBALYear = YEAR(TODAY).
                         ELSE LI_FUNDBALYear = INTEGER(FUNDBAL.Fiscal_Year).

CLEAN-PIN:
DO TRANSACTION
   ON ERROR  UNDO CLEAN-PIN,  RETURN "ERROR"
   ON ENDKEY UNDO CLEAN-PIN,  RETURN "ERROR"
   ON STOP   UNDO CLEAN-PIN,  RETURN "ERROR"
   ON QUIT   UNDO CLEAN-PIN,  RETURN "ERROR":
   RUN lib\GetPName.p (PI_OrgPIN, no, OUTPUT LC_OldName).
/*   MESSAGE "GETPNAME = " PI_OrgPIN LC_OldName.*/
   ASSIGN LC_Msg = "*** OLD PIN: " + STRING(PI_OrgPIN, ">>>>>>>9") + " - " + LC_OldName.
   DISPLAY STREAM DblStream 
           "" SKIP(1)
           LC_Msg       AT 5
      WITH FRAME HDR-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.
   RUN lib\GetPName.p (PI_NewPIN, no, OUTPUT LC_NewName).
/*   MESSAGE "GETPNAMENEW = " PI_NewPIN LC_NewName.*/
   ASSIGN LC_Msg = "    BECOMES: " + STRING(PI_NewPIN, ">>>>>>>9") + " - " + LC_NewName +
                        " (" + STRING(TIME,"HH:MM:SS") + ")".
   DISPLAY STREAM DblStream 
           LC_Msg       AT 5 SKIP(1)
      WITH FRAME HDR1-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.

   /* ADDRESS */
   LC_OrgAdrList = FILL(",", 99).
   DEF BUFFER B-ADDRESS    FOR ADDRESS.
   FIND LAST ADDRESS WHERE ADDRESS.PIN = PI_NewPIN NO-LOCK NO-ERROR.
   IF NOT AVAILABLE ADDRESS THEN LI_Next = 0.
                            ELSE LI_Next = ADDRESS.Adr_Seq.
   FOR EACH ADDRESS WHERE ADDRESS.PIN = PI_OrgPIN NO-LOCK
       ON ERROR  UNDO CLEAN-PIN,  RETURN "ERROR"
       ON ENDKEY UNDO CLEAN-PIN,  RETURN "ERROR"
       ON STOP   UNDO CLEAN-PIN,  RETURN "ERROR"
       ON QUIT   UNDO CLEAN-PIN,  RETURN "ERROR":

       FIND B-ADDRESS WHERE RECID(B-ADDRESS) = RECID(ADDRESS) 
                      EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE B-ADDRESS THEN UNDO CLEAN-PIN, RETURN "ERR-ADDRESS".
       ASSIGN LI_Old            = B-ADDRESS.Adr_Seq
              B-ADDRESS.Adr_Seq = B-ADDRESS.Adr_Seq + LI_Next
              B-ADDRESS.PIN     = PI_NewPIN
              ENTRY(LI_Old, LC_OrgAdrList) = TRIM(STRING(B-ADDRESS.Adr_Seq)).
           /* LC_OrgAdrList     = LC_OrgAdrList + "," + TRIM(STRING(B-ADDRESS.Adr_Seq,">>9")). */
       ASSIGN LC_Msg = "- Address# " + STRING(LI_Old, ">99") + " - Becomes Adr#" + 
                                       STRING(B-ADDRESS.Adr_Seq, ">99").
       DISPLAY STREAM DblStream 
               LC_Msg   AT 15
          WITH FRAME MSG-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.
   END.
/* LC_OrgAdrList = (IF LC_OrgAdrList <> "" THEN SUBSTR(LC_OrgAdrList,2) ELSE "").  */

   /* ACCOUNTS */
   LC_OrgAccList = FILL(",", 99).
   DEF BUFFER B-ACCOUNTS   FOR ACCOUNTS.
   DEF BUFFER B-BANKCLR    FOR BANKCLR.
   FIND LAST ACCOUNTS WHERE ACCOUNTS.PIN = PI_NewPIN NO-LOCK NO-ERROR.
   IF NOT AVAILABLE ACCOUNTS THEN LI_Next = 0.
                             ELSE LI_Next = ACCOUNTS.PIN_Seq.
   FOR EACH ACCOUNTS WHERE ACCOUNTS.PIN = PI_OrgPIN NO-LOCK
       ON ERROR  UNDO CLEAN-PIN,  RETURN "ERROR"
       ON ENDKEY UNDO CLEAN-PIN,  RETURN "ERROR"
       ON STOP   UNDO CLEAN-PIN,  RETURN "ERROR"
       ON QUIT   UNDO CLEAN-PIN,  RETURN "ERROR":
       FIND B-ACCOUNTS WHERE RECID(B-ACCOUNTS) = RECID(ACCOUNTS) 
                       EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE B-ACCOUNTS THEN UNDO CLEAN-PIN, RETURN "ERR-ACCOUNTS".
       ASSIGN LI_Old             = B-ACCOUNTS.PIN_Seq
              B-ACCOUNTS.PIN_Seq = B-ACCOUNTS.PIN_Seq + LI_Next
              B-ACCOUNTS.PIN     = PI_NewPIN
              B-ACCOUNTS.Acc_Name = B-ACCOUNTS.Acc_Name + 
                                    " (Replaced: " + TRIM(STRING(ACCOUNTS.PIN)) + "-" + TRIM(STRING(ACCOUNTS.PIN_Seq,">99")) + ")"
              ENTRY(LI_Old, LC_OrgAccList) = TRIM(STRING(B-ACCOUNTS.PIN_Seq)).
              /* LC_OrgAccList      = LC_OrgAccList + "," + TRIM(STRING(B-ACCOUNTS.PIN_Seq, ">>9")). */
       ASSIGN LC_Msg = "- Account#" + TRIM(STRING(PI_OrgPIN)) + "-" + STRING(LI_Old, ">99") + " - Becomes A/c#" + 
                                      TRIM(STRING(PI_NewPIN)) + "-" + STRING(B-ACCOUNTS.PIN_Seq, ">99").
       DISPLAY STREAM DblStream 
               LC_Msg   AT 15
          WITH FRAME AMSG-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.

       IF ACCOUNTS.Adr_Seq > 0 AND
          NUM-ENTRIES(LC_OrgAdrList) >= ACCOUNTS.Adr_Seq THEN
          ASSIGN B-ACCOUNTS.Adr_Seq = INTEGER(ENTRY(ACCOUNTS.Adr_Seq, LC_OrgAdrList)).
       ELSE 
          ASSIGN B-ACCOUNTS.Adr_Seq = 0.
   END.
/* LC_OrgAccList = (IF LC_OrgAccList <> "" THEN SUBSTR(LC_OrgAccList,2) ELSE "").  */
   /* BANKCLR */
      IF CAN-FIND(BANKS WHERE BANKS.PIN = PI_OrgPIN NO-LOCK) THEN DO:
         FOR EACH BANKS   WHERE BANKS.PIN = PI_OrgPIN NO-LOCK,
             EACH BANKCLR WHERE BANKCLR.BankNo = BANKS.BankNo NO-LOCK:
             FIND B-BANKCLR WHERE RECID(B-BANKCLR) = RECID(BANKCLR)
                            EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
             IF NOT AVAILABLE B-BANKCLR THEN UNDO CLEAN-PIN, RETURN "ERR-BANKCLR".
             ASSIGN LI_Old           = B-BANKCLR.PIN_Seq
                    B-BANKCLR.PIN_Seq = B-BANKCLR.PIN_Seq + LI_Next
                    LC_Msg = "- Bank.Clr PIN Seq#" + TRIM(STRING(PI_OrgPIN)) + "-" + STRING(LI_Old, ">99") + " - Becomes C/Card# " + 
                               TRIM(STRING(PI_NewPIN)) + "-" + STRING(B-BANKCLR.PIN_Seq, ">99").
             DISPLAY STREAM DblStream 
                     LC_Msg   AT 15
                WITH FRAME BBRMSG-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.
         END.
      END.
   
   /* CRCARDS */
   LC_OrgCCList = FILL(",", 99).
   DEF BUFFER B-CRCARDS    FOR CRCARDS.
   FIND LAST CRCARDS WHERE CRCARDS.PIN = PI_NewPIN NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CRCARDS THEN LI_Next = 0.
                            ELSE LI_Next = CRCARDS.CC_Seq.
   FOR EACH CRCARDS WHERE CRCARDS.PIN = PI_OrgPIN NO-LOCK
       ON ERROR  UNDO CLEAN-PIN,  RETURN "ERROR"
       ON ENDKEY UNDO CLEAN-PIN,  RETURN "ERROR"
       ON STOP   UNDO CLEAN-PIN,  RETURN "ERROR"
       ON QUIT   UNDO CLEAN-PIN,  RETURN "ERROR":
       FIND B-CRCARDS WHERE RECID(B-CRCARDS) = RECID(CRCARDS) 
                       EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE B-CRCARDS THEN UNDO CLEAN-PIN, RETURN "ERR-CRCARDS".
       ASSIGN LI_Old           = B-CRCARDS.CC_Seq
              B-CRCARDS.CC_Seq = B-CRCARDS.CC_Seq + LI_Next
              B-CRCARDS.PIN    = PI_NewPIN
              ENTRY(LI_Old, LC_OrgCCList) = TRIM(STRING(B-CRCARDS.CC_Seq)).
           /* LC_OrgCCList     = LC_OrgCCList + "," + TRIM(STRING(B-CRCARDS.CC_Seq, ">>9")). */
       ASSIGN LC_Msg = "- C/Card#" + TRIM(STRING(PI_OrgPIN)) + "-" + STRING(LI_Old, ">99") + " - Becomes C/Card# " + 
                                     TRIM(STRING(PI_NewPIN)) + "-" + STRING(B-CRCARDS.CC_Seq, ">99").
       DISPLAY STREAM DblStream 
               LC_Msg   AT 15
          WITH FRAME BMSG-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.
   END.
/* LC_OrgCCList = (IF LC_OrgCCList <> "" THEN SUBSTR(LC_OrgCCList,2) ELSE "").  */

   /* FISCAL YEAR BASED TABLES */
   DEF BUFFER B-TPACCTF    FOR TPACCTF.
   DEF BUFFER B-GLDOCDET   FOR GLDOCDET.
   DO i = LI_Year TO YEAR(TODAY):
      LC_Year = STRING(i, "9999").
      /* TPACCTF */
      FOR EACH TPACCTF WHERE TPACCTF.Fiscal_Year = LC_Year
                         AND TPACCTF.PIN         = PI_OrgPIN NO-LOCK
          ON ERROR  UNDO CLEAN-PIN,  RETURN "ERROR"
          ON ENDKEY UNDO CLEAN-PIN,  RETURN "ERROR"
          ON STOP   UNDO CLEAN-PIN,  RETURN "ERROR"
          ON QUIT   UNDO CLEAN-PIN,  RETURN "ERROR":
          FIND B-TPACCTF WHERE RECID(B-TPACCTF) = RECID(TPACCTF) 
                          EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
          IF NOT AVAILABLE B-TPACCTF THEN UNDO CLEAN-PIN, RETURN "ERR-TPACCTF".
          ASSIGN LI_Old            = B-TPACCTF.PIN_Seq
                 B-TPACCTF.PIN     = PI_NewPIN
                 B-TPACCTF.PIN_Seq = INTEGER(ENTRY(LI_Old, LC_OrgAccList)).
          ASSIGN LC_Msg = "Fiscal Year: " + LC_Year + " Balance of A/c#" + TRIM(STRING(PI_OrgPIN)) + "-" + STRING(LI_Old, ">99") + " - Moved to A/c#" + 
                                                TRIM(STRING(PI_NewPIN)) + "-" + STRING(B-TPACCTF.PIN_Seq, ">99").
          DISPLAY STREAM DblStream 
                  LC_Msg   AT 15
             WITH FRAME CMSG-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.
      END.
   END.

   /* FUNDBAL */
   DEF BUFFER B-FUNDBAL FOR FUNDBAL.
   DO i = LI_FUNDBALYear TO YEAR(TODAY):
      LC_Year = STRING(i, "9999").
      FOR EACH FUNDBAL WHERE FUNDBAL.Fiscal_Year = LC_Year
                         AND FUNDBAL.PIN         = PI_OrgPIN NO-LOCK
          ON ERROR  UNDO CLEAN-PIN,  RETURN "ERROR"
          ON ENDKEY UNDO CLEAN-PIN,  RETURN "ERROR"
          ON STOP   UNDO CLEAN-PIN,  RETURN "ERROR"
          ON QUIT   UNDO CLEAN-PIN,  RETURN "ERROR":
          FIND B-FUNDBAL WHERE RECID(B-FUNDBAL) = RECID(FUNDBAL) 
                          EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
          IF NOT AVAILABLE B-FUNDBAL THEN UNDO CLEAN-PIN, RETURN "ERR-FUNDBAL".
          ASSIGN B-FUNDBAL.PIN     = PI_NewPIN.
          ASSIGN LC_Msg = "Fiscal Year: " + LC_Year + " of Fund Balance of A/c# " + TRIM(STRING(PI_OrgPIN)) +
                                            " Moved to A/c# " + TRIM(STRING(PI_NewPIN)).
          DISPLAY STREAM DblStream 
                  LC_Msg   AT 15
             WITH FRAME CFUNDBAL-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.
      END.
   END.

   /* GLDOCDET */
   ASSIGN LI_Old = 0
          LI_Ctr = 0.
   FOR EACH GLDOCDET WHERE GLDOCDET.PIN = PI_OrgPIN NO-LOCK
       ON ERROR  UNDO CLEAN-PIN,  RETURN "ERROR"
       ON ENDKEY UNDO CLEAN-PIN,  RETURN "ERROR"
       ON STOP   UNDO CLEAN-PIN,  RETURN "ERROR"
       ON QUIT   UNDO CLEAN-PIN,  RETURN "ERROR":
/*       message "gl1" GLDOCDET.PIN GLDOCDET.PIN_Seq GLDOCDET.Fiscal_Year GLDOCDET.Station_No GLDOCDET.Doc_No.*/
       FIND B-GLDOCDET WHERE RECID(B-GLDOCDET) = RECID(GLDOCDET) 
                       EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE B-GLDOCDET THEN UNDO CLEAN-PIN, RETURN "ERR-GLDOCDET".
       ASSIGN B-GLDOCDET.PIN = PI_NewPIN
              LI_Old         = LI_Old + 1
              B-GLDOCDET.PIN_Seq = INTEGER(ENTRY(GLDOCDET.PIN_Seq, LC_OrgAccList)).
       FIND CFLOWTRN WHERE CFLOWTRN.CFYear  = INTEGER(GLDOCDET.Fiscal_Year)
                       AND CFLOWTRN.CFDocNo = (GLDOCDET.Station_No * 10000000) + GLDOCDET.Doc_No
                     EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE CFLOWTRN THEN DO:
          IF LOCKED CFLOWTRN THEN UNDO CLEAN-PIN, RETURN "ERR-CFLOWTRN".
       END.
       ELSE DO:
          ASSIGN CFLOWTRN.PIN = PI_NewPIN
                 CFLOWTRN.PIN_Seq = (IF CFLOWTRN.PIN_Seq > 0 THEN INTEGER(ENTRY(CFLOWTRN.PIN_Seq, LC_OrgAccList)) ELSE 0)
                 LI_Ctr       = LI_Ctr + 1.
          RELEASE CFLOWTRN.
       END.
   END.
   IF LI_Old > 0 THEN DO:
      ASSIGN LC_Msg = "- All Accounts:" + TRIM(STRING(LI_Old)) + " Accounting Movements Updated.".
      DISPLAY STREAM DblStream 
              LC_Msg   AT 15
         WITH FRAME DMSG-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.
   END.
   IF LI_Ctr > 0 THEN DO:
      ASSIGN LC_Msg = "- " + LC_Year + " #C/F Movements:" + STRING(LI_Ctr, ">>>,>>>>>9").
      DISPLAY STREAM DblStream 
              LC_Msg   AT 15
         WITH FRAME EMSG-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.
   END.

   /* Claims */
   {util\DblTableCLAIMS.i CLAIMS}            /* CLAIMS */

   ASSIGN LI_Ctr = 0
          cToken = "HC$" + TRIM(STRING(PI_OrgPIN)).
   FOR EACH CLAIMS WHERE CLAIMS.MedIndex CONTAINS cToken NO-LOCK:
       FIND B-CLAIMS WHERE RECID(B-CLAIMS) = RECID(CLAIMS) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE B-CLAIMS THEN DO:
          IF LOCKED B-CLAIMS THEN UNDO CLEAN-PIN, RETURN "ERR-H-MEDINDEX".
       END.
       ELSE DO:
          ASSIGN B-CLAIMS.MedIndex = REPLACE(B-CLAIMS.MedIndex, cToken, "HC$" + TRIM(STRING(PI_NewPIN,">>>>>>>>>9")))
                 LI_Ctr       = LI_Ctr + 1.
       END.
   END.
   IF LI_Ctr > 0 THEN DO:
      ASSIGN LC_Msg = "- Claims(HCP):" + TRIM(STRING(LI_Ctr)) + " Claims Records Updated.".
      DISPLAY STREAM DblStream 
              LC_Msg   AT 15
         WITH FRAME EMSG-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.
   END.

   ASSIGN LI_Ctr = 0
          cToken = "DR$" + TRIM(STRING(PI_OrgPIN)).
   FOR EACH CLAIMS WHERE CLAIMS.MedIndex CONTAINS cToken NO-LOCK:
       FIND B-CLAIMS WHERE RECID(B-CLAIMS) = RECID(CLAIMS) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE B-CLAIMS THEN DO:
          IF LOCKED B-CLAIMS THEN UNDO CLEAN-PIN, RETURN "ERR-H-MEDINDEX".
       END.
       ELSE DO:
          ASSIGN B-CLAIMS.MedIndex = REPLACE(B-CLAIMS.MedIndex, cToken, "DR$" + TRIM(STRING(PI_NewPIN,">>>>>>>>>9")))
                 LI_Ctr       = LI_Ctr + 1.
       END.
   END.
   IF LI_Ctr > 0 THEN DO:
      ASSIGN LC_Msg = "- Claims(DR):" + TRIM(STRING(LI_Ctr)) + " Claims Records Updated.".
      DISPLAY STREAM DblStream 
              LC_Msg   AT 15
         WITH FRAME EMSG-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.
   END.

   ASSIGN LI_Ctr = 0
          cToken = "CP$" + TRIM(STRING(PI_OrgPIN)) + "$*".
   FOR EACH CLAIMS WHERE CLAIMS.MedIndex CONTAINS cToken NO-LOCK:
       FIND B-CLAIMS WHERE RECID(B-CLAIMS) = RECID(CLAIMS) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE B-CLAIMS THEN DO:
          IF LOCKED B-CLAIMS THEN UNDO CLEAN-PIN, RETURN "ERR-H-MEDINDEX".
       END.
       ELSE DO:
          ASSIGN cFrom  = "CP$" + TRIM(STRING(PI_OrgPIN)) + "$"
                 cTo    = "CP$" + TRIM(STRING(PI_NewPIN)) + "$"
                 B-CLAIMS.MedIndex = REPLACE(B-CLAIMS.MedIndex, cFrom, cTo)
                 LI_Ctr       = LI_Ctr + 1.
       END.
   END.
   IF LI_Ctr > 0 THEN DO:
      ASSIGN LC_Msg = "- Claims(CP):" + TRIM(STRING(LI_Ctr)) + " Claims Records Updated.".
      DISPLAY STREAM DblStream 
              LC_Msg   AT 15
         WITH FRAME EMSG-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.
   END.

   /* STANDARD TABLES */
   {util\DblTable.i AGENTS}            /* AGENTS */
   {util\DblTable.i ALPINSCVR}         /* ALPINSCVR */
   {util\DblTable.i BANKS}             /* BANKS */
   {util\DblTable.i BLACKLST}          /* BLACKLST */
   {util\DblTable.i CCARDSP}           /* CCARDSP */
   {util\DblTable.i CLAIMDET}          /* CLAIMDET */
                                       /* CLAIMS is Solved Above */
   {util\DblTable.i COLLECTOR}         /* COLLECTOR */
   {util\DblTable.i DOCTORS}           /* DOCTORS */
   {util\DblTable.i EMPLOYEE}          /* EMPLOYEE */
   {util\DblTable.i EXPERT}            /* EXPERT */
   {util\DblTable.i FACESS}            /* FACESS */
   {util\DblTable.i FACSUM}            /* FACSUM */
   {util\DblTable.i FACULT}            /* FACULT */
   {util\DblTable.i FLEETPOL}          /* FLEETPOL */
       {util\DblTableFUNDS.i FUNDS}    /* FUNDS */
                                       /* GROUPS is Solved Below */
   {util\DblTablexPIN.i GRPHCP HCP-PIN} /* GRPHCP */
   {util\DblTableGRPMBR.i GRPMBR}      /* GRPMBR */

   {util\DblTable.i HCPTARIF}          /* HCPTARIF */
   {util\DblTable.i HOSPCONT}          /* HOSPCONT */
   {util\DblTable.i HOSPITAL}          /* HOSPITAL */
   {util\DblTable.i INSURCO}           /* INSURCO */
   {util\DblTableInvoices.i INVOICES}  /* INVOICES */
   {util\DblTableMEDBRHCP.i MEDBRHCP}  /* MEDBRHCP */
   {util\DblTable.i MEDNWRK}           /* MEDNWRK */
   {util\DblTable.i MEDSUBL}           /* MEDSUBL */
   {util\DblTableMSMADEP.i MSMADEP}    /* MSMADEP */

   {util\DblTable.i ORDHDR}            /* ORDHDR */
   {util\DblTable.i ORDTRN}            /* ORDTRN */
   {util\DblTable.i OUTBAL}            /* OUTBAL */
   {util\DblTable.i OUTHDR}            /* OUTHDR */
   {util\DblTable.i PERDATA}           /* PERDATA */
   {util\DblTablePERFORID.i PERFORID}  /* PERFORID */
   {util\DblTable.i POFSALE}           /* POFSALE */
   
   {util\DblTable.i RIACDET}           /* RIACDET */
   {util\DblTable.i SMADRV}            /* SMADRV */

   {util\DblTable.i TPAREF}            /* TPAREF */
   {util\DblTable.i TPIDPIN}           /* TPIDPIN */
   {util\DblTable.i TTYSECUR}          /* TTYSECUR */
   {util\DblTable.i ULPALERT}           /* ULPALERT */
   {util\DblTable.i ULPTRANS}           /* ULPTRANS */
   {util\DblTableUNPAID.i UNPAID}      /* UNPAID */
   {util\DblTable.i UNUSED}            /* UNUSED */
   

   /* BANKAC */
   DEF BUFFER B-BANKAC   FOR BANKAC.
   LI_Ctr = 0.
   FOR EACH BANKAC WHERE BANKAC.PIN = PI_OrgPIN NO-LOCK
       ON ERROR  UNDO CLEAN-PIN,  RETURN "ERROR"
       ON ENDKEY UNDO CLEAN-PIN,  RETURN "ERROR"
       ON STOP   UNDO CLEAN-PIN,  RETURN "ERROR"
       ON QUIT   UNDO CLEAN-PIN,  RETURN "ERROR":
       FIND B-BANKAC WHERE RECID(B-BANKAC) = RECID(BANKAC) 
                     EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE B-BANKAC THEN UNDO CLEAN-PIN, RETURN "ERR-BANKAC".
       ASSIGN B-BANKAC.PIN     = PI_NewPIN
              LI_Old = B-BANKAC.PIN_Seq
              B-BANKAC.PIN_Seq = INTEGER(ENTRY(LI_Old, LC_OrgAccList))
              LI_Ctr = LI_Ctr + 1.
   END.
   IF LI_Ctr > 0 THEN DO:
      ASSIGN LC_Msg = "- Bank A/cs" + TRIM(STRING(LI_Ctr)) + " Records Changed.".
      DISPLAY STREAM DblStream 
              LC_Msg   AT 15
         WITH FRAME GMSG-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.
   END.

   /* OGCHK */
   
   DEF BUFFER B-OGCHK   FOR OGCHK.
   LI_Ctr = 0.
   FOR EACH OGCHK WHERE OGCHK.PIN = PI_OrgPIN NO-LOCK
       ON ERROR  UNDO CLEAN-PIN,  RETURN "ERROR"
       ON ENDKEY UNDO CLEAN-PIN,  RETURN "ERROR"
       ON STOP   UNDO CLEAN-PIN,  RETURN "ERROR"
       ON QUIT   UNDO CLEAN-PIN,  RETURN "ERROR":
       FIND B-OGCHK WHERE RECID(B-OGCHK) = RECID(OGCHK) 
                    EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE B-OGCHK THEN UNDO CLEAN-PIN, RETURN "ERR-OGCHK".
       ASSIGN B-OGCHK.PIN     = PI_NewPIN
              LI_Old = B-OGCHK.PIN_Seq
              B-OGCHK.PIN_Seq = INTEGER(ENTRY(LI_Old, LC_OrgAccList))
              LI_Ctr = LI_Ctr + 1.
   END.
   IF LI_Ctr > 0 THEN DO:
      ASSIGN LC_Msg = "- Bank O/G Checks" + TRIM(STRING(LI_Ctr)) + " Records Changed.".
      DISPLAY STREAM DblStream 
              LC_Msg   AT 15
         WITH FRAME OGMSG-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.
   END.

   /* GROUPS */
   DEF BUFFER B-GROUPS   FOR GROUPS.
   LI_Ctr = 0.
   FOR EACH GROUPS WHERE GROUPS.PIN = PI_OrgPIN NO-LOCK
       ON ERROR  UNDO CLEAN-PIN,  RETURN "ERROR"
       ON ENDKEY UNDO CLEAN-PIN,  RETURN "ERROR"
       ON STOP   UNDO CLEAN-PIN,  RETURN "ERROR"
       ON QUIT   UNDO CLEAN-PIN,  RETURN "ERROR":
       FIND B-GROUPS WHERE RECID(B-GROUPS) = RECID(GROUPS) 
                       EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE B-GROUPS THEN UNDO CLEAN-PIN, RETURN "ERR-GROUPS".
       ASSIGN B-GROUPS.PIN = PI_NewPIN
              LI_Ctr = LI_Ctr + 1.
       IF GROUPS.Adr_Seq > 0 AND
          NUM-ENTRIES(LC_OrgAdrList) >= GROUPS.Adr_Seq THEN
          ASSIGN B-GROUPS.Adr_Seq = INTEGER(ENTRY(GROUPS.Adr_Seq, LC_OrgAdrList)).
       ELSE 
          ASSIGN B-GROUPS.Adr_Seq = 0.
   END.
   IF LI_Ctr > 0 THEN DO:
      ASSIGN LC_Msg = "- Group Schemes:" + TRIM(STRING(LI_Ctr)) + " Records Changed.".
      DISPLAY STREAM DblStream 
              LC_Msg   AT 15
         WITH FRAME OGMSG-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.
   END.

   /* POLCOM RELATED TABLES */
   DEF BUFFER B-POLCOM    FOR POLCOM.
   DEF BUFFER B-SMAMVI    FOR SMAMVI.
   DEF BUFFER B-SMALIFE   FOR SMALIFE.
   DEF BUFFER B-SUBFYL    FOR SUBFYL.
   /* DEF BUFFER B-Apntmnt   FOR Apntmnt. - NOT APPLICABLE FOR SNA */
   FOR EACH POLCOM WHERE POLCOM.PIN = PI_OrgPIN NO-LOCK
       ON ERROR  UNDO CLEAN-PIN,  RETURN "ERROR"
       ON ENDKEY UNDO CLEAN-PIN,  RETURN "ERROR"
       ON STOP   UNDO CLEAN-PIN,  RETURN "ERROR"
       ON QUIT   UNDO CLEAN-PIN,  RETURN "ERROR":
       FIND B-POLCOM WHERE RECID(B-POLCOM) = RECID(POLCOM) 
                       EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE B-POLCOM THEN UNDO CLEAN-PIN, RETURN "ERR-POLCOM".
       ASSIGN B-POLCOM.PIN = PI_NewPIN.
/*       MESSAGE "POLCOM "  B-POLCOM.PIN PI_NewPIN.     */
       ASSIGN LC_Msg = "- Policy no: " + TRIM(POLCOM.Product) + "/" +
                                     TRIM(STRING(POLCOM.Policy_No)) + "-" +
                                     STRING(POLCOM.Policy_Seq,"9999") + 
                                     " s/n: " + TRIM(STRING(POLCOM.Pol_SerNo)) +
                                     " Status: " + POLCOM.Status_Code + " R/T: " + POLCOM.Rec_Type +
                                     " Policy Name: " + POLCOM.PolicyName.
       DISPLAY STREAM DblStream 
               LC_Msg   AT 15
          WITH FRAME POLMSG-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.
       IF B-POLCOM.InsPIN  = PI_OrgPIN THEN B-POLCOM.InsPIN = PI_NewPIN.
       /* Since we are Processing the Policy Record - let's dot it now */
       IF B-POLCOM.Acc_PIN = PI_OrgPIN THEN DO:
          ASSIGN B-POLCOM.Acc_PIN = PI_NewPIN.
          CASE B-POLCOM.Pay_Mode:
               WHEN "A" THEN DO:                /* Adjust A/c no. */
                  IF POLCOM.Acc_PIN_Seq > 0 THEN DO:
                     ASSIGN LI_Old = POLCOM.Acc_PIN_Seq
                         B-POLCOM.Acc_PIN_Seq = INTEGER(ENTRY(LI_Old, LC_OrgAccList)).
                  END.
                END.
               WHEN "K" THEN DO:                /* Adjust C/C no. */
                   IF POLCOM.CC_Seq > 0 THEN DO:   /* Adjust C/C no. */
                      ASSIGN LI_Old = POLCOM.CC_Seq
                          B-POLCOM.CC_Seq = INTEGER(ENTRY(LI_Old, LC_OrgCCList)).
                   END.
                END.
               WHEN "B" THEN DO:                /* Adjust Bank Branch no. */
                  ASSIGN B-POLCOM.Acc_PIN_Seq = 0.  /* Too Bad - we can't solve this */
                END.
          END CASE.
       END.
       
       IF POLCOM.Adr_Seq > 0 AND                /* Address No.*/
          NUM-ENTRIES(LC_OrgAdrList) >= POLCOM.Adr_Seq THEN
          ASSIGN B-POLCOM.Adr_Seq = INTEGER(ENTRY(POLCOM.Adr_Seq, LC_OrgAdrList)).
       ELSE 
          ASSIGN B-POLCOM.Adr_Seq = 0.
       
       /* SUBFYL */
       FOR EACH SUBFYL WHERE SUBFYL.Product   = POLCOM.Product 
                         AND SUBFYL.Policy_No = POLCOM.Policy_No
                         AND SUBFYL.PIN       = PI_OrgPIN NO-LOCK
           ON ERROR  UNDO CLEAN-PIN,  RETURN "ERROR"
           ON ENDKEY UNDO CLEAN-PIN,  RETURN "ERROR"
           ON STOP   UNDO CLEAN-PIN,  RETURN "ERROR"
           ON QUIT   UNDO CLEAN-PIN,  RETURN "ERROR":
           FIND B-SUBFYL WHERE RECID(B-SUBFYL) = RECID(SUBFYL) 
                          EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
           IF NOT AVAILABLE B-SUBFYL THEN UNDO CLEAN-PIN, RETURN "ERR-SUBFYL".
           ASSIGN B-SUBFYL.PIN = PI_NewPIN.
       END.
       {util\DblTableSMA.i}

       /* Apntmnt - NOT APPLICABLE FOR SNA
       FOR EACH APNTMNT WHERE APNTMNT.Pol_Serno = polcom.pol_serno
                          AND APNTMNT.Pin       = Pi_OrgPin NO-LOCK
             ON ERROR  UNDO CLEAN-PIN,  RETURN "ERROR"
             ON ENDKEY UNDO CLEAN-PIN,  RETURN "ERROR"
             ON STOP   UNDO CLEAN-PIN,  RETURN "ERROR"
             ON QUIT   UNDO CLEAN-PIN,  RETURN "ERROR":
           FIND B-APNTMNT WHERE RECID(B-APNTMNT) = RECID(APNTMNT) 
                          EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
           IF NOT AVAILABLE B-APNTMNT THEN UNDO CLEAN-PIN, RETURN "ERR-APNTMNT".
              ASSIGN B-APNTMNT.PIN = PI_NewPIN
                     /*B-Apntmnt.HCP = PI_NewPIN    ? TONY : isn't it wrong to assign the hcp???*/
                     LC_MSG         = "APNTMNT - Pin:"        + TRIM(string(Apntmnt.pin)) + "-" + 
                                      " Refer Code: " + TRIM(Apntmnt.refercode)   + "-" + 
                                      " Serial No:"   + TRIM(STRING(Apntmnt.serialno)).
              DISPLAY STREAM DblStream 
                      LC_Msg   AT 15
              WITH FRAME ApntmntMSG-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.                      
       END.  */
   END.  

   /* DEF BUFFER B-Appntw FOR Appntw.  NOT APPLICABLE FOR SNA */
   /* DEF BUFFER B-ALPCLAIM FOR ALPCLAIM. - NOT APPLICABLE FOR SNA */
   /* Appntw - NOT APPLICABLE FOR SNA
   FOR EACH APPNTW WHERE APPNTW.pin = Pi_orgpin NO-LOCK
       ON ERROR  UNDO clean-Pin , RETURN "error"
       ON ENDKEY UNDO clean-Pin , RETURN "error"
       ON STOP   UNDO clean-Pin , RETURN "error"
       ON QUIT   UNDO clean-Pin , RETURN "error":
       FIND B-APPNTW WHERE RECID(B-APPNTW) = RECID(APPNTW)
                       EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAIL B-APPNTW THEN UNDO clean-pin , RETURN "Err-Appntw".
          ASSIGN B-APPNTW.PIN = Pi_NewPin
                 LC_MSG       = "APPNTW - Agency:"    + TRIM(string(APPNTW.agencyno)) + "/" + 
                                " Outlet No: " + TRIM(STRING(APPNTW.outlet)) + "-" + 
                                " Pin:"        + TRIM(STRING(APPNTW.pin)).
                 DISPLAY STREAM DblStream 
                         LC_Msg   AT 15
                 WITH FRAME AppntwMSG-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.                      
   END.  */

   /* AlpCLaim - NOT APPLICABLE FOR SNA
   FOR EACH ALPCLAIM WHERE ALPCLAIM.pin = Pi_orgpin NO-LOCK
       ON ERROR  UNDO clean-Pin , RETURN "error"
       ON ENDKEY UNDO clean-Pin , RETURN "error"
       ON STOP   UNDO clean-Pin , RETURN "error"
       ON QUIT   UNDO clean-Pin , RETURN "error":
       FIND B-ALPCLAIM WHERE RECID(B-ALPCLAIM) = RECID(ALPCLAIM)
                       EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAIL B-ALPCLAIM THEN UNDO clean-pin , RETURN "Err-ALPCLAIM".
          ASSIGN B-ALPCLAIM.pin = Pi_NewPin
                 LC_MSG         = "ALPCLAIM - Product:"   + TRIM(ALPCLAIM.product) + "/" + 
                                  " Policy No: " + TRIM(STRING(ALPCLAIM.policy_no)) + "-" + 
                                  " Pin:"        + TRIM(STRING(ALPCLAIM.pin)).
                 DISPLAY STREAM DblStream 
                         LC_Msg   AT 15
                 WITH FRAME AlpClaimMSG-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.                      
   END. */
   /* INSURED RELATED TABLES */
   DEF BUFFER B-INSURED   FOR INSURED.
   DEF BUFFER B-ALPINS    FOR ALPINS.
   DEF BUFFER B-ALPTRM    FOR ALPTRM.
   DEF BUFFER C-FACESS    FOR FACESS.
   /* DEF BUFFER B-poluwreq  FOR poluwreq.  NOT APPLICABLE FOR SNA */
   DEF BUFFER B-UWQANSWER FOR UWQANSWER.

   FOR EACH INSURED WHERE INSURED.PIN = PI_OrgPIN NO-LOCK
       ON ERROR  UNDO CLEAN-PIN,  RETURN "ERROR"
       ON ENDKEY UNDO CLEAN-PIN,  RETURN "ERROR"
       ON STOP   UNDO CLEAN-PIN,  RETURN "ERROR"
       ON QUIT   UNDO CLEAN-PIN,  RETURN "ERROR":
       FIND B-INSURED WHERE RECID(B-INSURED) = RECID(INSURED) 
                       EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE B-INSURED THEN UNDO CLEAN-PIN, RETURN "ERR-INSURED".
       ASSIGN B-INSURED.PIN = PI_NewPIN NO-ERROR.
       
       /* Go Back and Patch POLCOM Records */
       IF INSURED.Product = "_GR" THEN NEXT.  /* Disregard Group Policies */
       DO i = 1 To 10:     /* For all Record types */
          FOR EACH POLCOM WHERE POLCOM.Rec_Type  = STRING((i - 1), "9")
                            AND POLCOM.Product   = INSURED.Product
                            AND POLCOM.Policy_No = INSURED.Policy_No 
                            NO-LOCK
              ON ERROR  UNDO CLEAN-PIN,  RETURN "ERROR"
              ON ENDKEY UNDO CLEAN-PIN,  RETURN "ERROR"
              ON STOP   UNDO CLEAN-PIN,  RETURN "ERROR"
              ON QUIT   UNDO CLEAN-PIN,  RETURN "ERROR":
              IF POLCOM.InsPIN    = PI_OrgPIN THEN DO:
                  FIND B-POLCOM WHERE RECID(B-POLCOM) = RECID(POLCOM) 
                                EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
                  IF NOT AVAILABLE B-POLCOM THEN UNDO CLEAN-PIN, RETURN "ERR-POLCOM2".
                  ASSIGN B-POLCOM.InsPIN = PI_NewPIN.
              END.

              FOR EACH FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo
                                AND FACESS.InsPIN = PI_OrgPIN NO-LOCK:
                  FIND C-FACESS WHERE RECID(C-FACESS) = RECID(FACESS) 
                                EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
                  IF NOT AVAILABLE C-FACESS THEN UNDO CLEAN-PIN, RETURN "ERR-C-FACESS".
                  ASSIGN C-FACESS.InsPIN = PI_NewPIN.
              END.

              /* ALPINS */
              FOR EACH ALPINS WHERE ALPINS.Pol_SerNo = POLCOM.Pol_SerNo 
                                AND ALPINS.PIN       = PI_OrgPIN NO-LOCK
                  ON ERROR  UNDO CLEAN-PIN,  RETURN "ERROR"
                  ON ENDKEY UNDO CLEAN-PIN,  RETURN "ERROR"
                  ON STOP   UNDO CLEAN-PIN,  RETURN "ERROR"
                  ON QUIT   UNDO CLEAN-PIN,  RETURN "ERROR":
                  FIND B-ALPINS WHERE RECID(B-ALPINS) = RECID(ALPINS) 
                                 EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
                  IF NOT AVAILABLE B-ALPINS THEN UNDO CLEAN-PIN, RETURN "ERR-ALPINS".
                  ASSIGN B-ALPINS.PIN = PI_NewPIN.
              END.

              /* poluwreq - NOT APPLICABLE FOR SNA
              FOR EACH POLUWREQ WHERE POLUWREQ.Pol_Serno = POLCOM.pol_serno
                                  AND POLUWREQ.Pin       = Pi_OrgPin NO-LOCK
                  ON ERROR  UNDO CLEAN-PIN,  RETURN "ERROR"
                  ON ENDKEY UNDO CLEAN-PIN,  RETURN "ERROR"
                  ON STOP   UNDO CLEAN-PIN,  RETURN "ERROR"
                  ON QUIT   UNDO CLEAN-PIN,  RETURN "ERROR":
                  FIND B-POLUWREQ WHERE RECID(B-POLUWREQ) = RECID(POLUWREQ) 
                                 EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
                  IF NOT AVAILABLE B-POLUWREQ THEN UNDO CLEAN-PIN, RETURN "ERR-poluwreq".
                     ASSIGN B-POLUWREQ.PIN = PI_NewPIN.
              END.  */

              /* UWQANSWER */
              FOR EACH UWQANSWER WHERE UWQANSWER.Pol_Serno = POLCOM.pol_serno
                                   AND UWQANSWER.Pin       = Pi_OrgPin NO-LOCK
                  ON ERROR  UNDO CLEAN-PIN,  RETURN "ERROR"
                  ON ENDKEY UNDO CLEAN-PIN,  RETURN "ERROR"
                  ON STOP   UNDO CLEAN-PIN,  RETURN "ERROR"
                  ON QUIT   UNDO CLEAN-PIN,  RETURN "ERROR":
                  FIND B-UWQANSWER WHERE RECID(B-UWQANSWER) = RECID(UWQANSWER) 
                                 EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
                  IF NOT AVAILABLE B-UWQANSWER THEN UNDO CLEAN-PIN, RETURN "ERR-UWQANSWER".
                     ASSIGN B-UWQANSWER.PIN = PI_NewPIN.
              END.

              /* ALPTRM - ALPTRM.PIN was DELETED ?????
              FOR EACH ALPTRM WHERE ALPTRM.Pol_SerNo = POLCOM.Pol_SerNo 
                                AND ALPTRM.PIN       = PI_OrgPIN NO-LOCK
                  ON ERROR  UNDO CLEAN-PIN,  RETURN "ERROR"
                  ON ENDKEY UNDO CLEAN-PIN,  RETURN "ERROR"
                  ON STOP   UNDO CLEAN-PIN,  RETURN "ERROR"
                  ON QUIT   UNDO CLEAN-PIN,  RETURN "ERROR":
                  FIND B-ALPTRM WHERE RECID(B-ALPTRM) = RECID(ALPTRM) 
                                 EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
                  IF NOT AVAILABLE B-ALPTRM THEN UNDO CLEAN-PIN, RETURN "ERR-ALPTRM".
                  ASSIGN B-ALPTRM.PIN = PI_NewPIN.
              END.
              ***** Check this with DQ Database !!!!!!!! */
          END.
       END.
       RUN UpdateRICessions.
       IF RETURN-VALUE <> "" THEN UNDO CLEAN-PIN, RETURN "ERR-CESSION".
   END.

   /* RELATIONS */
   DEF BUFFER B-RELATIONS  FOR RELATIONS.
   FOR EACH RELATIONS WHERE RELATIONS.PIN = PI_OrgPIN NO-LOCK
       ON ERROR  UNDO CLEAN-PIN,  RETURN "ERROR"
       ON ENDKEY UNDO CLEAN-PIN,  RETURN "ERROR"
       ON STOP   UNDO CLEAN-PIN,  RETURN "ERROR"
       ON QUIT   UNDO CLEAN-PIN,  RETURN "ERROR":
       /* Check if Related PIN is Already Related to PI_NewPIN */
       FIND B-RELATIONS WHERE B-RELATIONS.PIN    = PI_NewPIN
                          AND B-RELATIONS.To_PIN = RELATIONS.To_PIN 
                           NO-LOCK NO-ERROR.
       IF AVAILABLE B-RELATIONS THEN DO:      /* DELETE RELATION */
          /* BUT First we MUST DELETE the Other way Relation */
          FIND B-RELATIONS WHERE B-RELATIONS.PIN    = RELATIONS.To_PIN 
                             AND B-RELATIONS.To_PIN = PI_OrgPIN
                           EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
          IF AVAILABLE B-RELATIONS THEN DO:
              LC_Msg = "- Relation: " + TRIM(STRING(B-RELATIONS.PIN)) + "-" + B-RELATIONS.Relation
                                      + TRIM(STRING(B-RELATIONS.TO_PIN)) + " DELETED.".
              DISPLAY STREAM DblStream 
                      LC_Msg   AT 15
                 WITH FRAME RELD1-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.
              DELETE B-RELATIONS.
          END.
          ELSE IF LOCKED B-RELATIONS THEN UNDO CLEAN-PIN, RETURN "ERR-RELATIONS".
          /* Delete Relation because it's already there */
          FIND B-RELATIONS WHERE RECID(B-RELATIONS) = RECID(RELATIONS) 
                           EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
          IF NOT AVAILABLE B-RELATIONS THEN UNDO CLEAN-PIN, RETURN "ERR-RLATIONS1".
          LC_Msg = "- Relation: " + TRIM(STRING(B-RELATIONS.PIN)) + "-" + B-RELATIONS.Relation
                                  + TRIM(STRING(B-RELATIONS.TO_PIN)) + " DELETED.".
          DISPLAY STREAM DblStream 
                  LC_Msg   AT 15
             WITH FRAME RELD1-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.
          DELETE B-RELATIONS.
          NEXT.
       END.
       FIND B-RELATIONS WHERE RECID(B-RELATIONS) = RECID(RELATIONS) 
                       EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE B-RELATIONS THEN UNDO CLEAN-PIN, RETURN "ERR-RELATIONS2".
       LC_Msg = "- Relation: " + TRIM(STRING(B-RELATIONS.PIN)) + "-" + B-RELATIONS.Relation
                               + TRIM(STRING(B-RELATIONS.TO_PIN)) + " Changed To: "
                               + TRIM(STRING(PI_NewPIN)) + "-" + B-RELATIONS.Relation
                               + TRIM(STRING(B-RELATIONS.TO_PIN)).
       DISPLAY STREAM DblStream 
               LC_Msg   AT 15
          WITH FRAME RELD1-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.
       ASSIGN B-RELATIONS.PIN = PI_NewPIN.
       /* we MUST UPDATE the Other way Relation */
       FIND B-RELATIONS WHERE B-RELATIONS.PIN    = RELATIONS.To_PIN 
                          AND B-RELATIONS.To_PIN = PI_OrgPIN
                        EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF AVAILABLE B-RELATIONS THEN DO:
           LC_Msg = "- Relation: " + TRIM(STRING(B-RELATIONS.PIN)) + "-" + B-RELATIONS.Relation
                                   + TRIM(STRING(B-RELATIONS.TO_PIN)) + " Changed To: "
                                   + TRIM(STRING(B-RELATIONS.PIN)) + "-" + B-RELATIONS.Relation
                                   + TRIM(STRING(PI_NewPIN)).
           DISPLAY STREAM DblStream 
                   LC_Msg   AT 15
              WITH FRAME RELD1-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.
           B-RELATIONS.To_PIN = PI_NewPIN.
       END.
       ELSE IF LOCKED B-RELATIONS THEN UNDO CLEAN-PIN, RETURN "ERR-RELATIONS3".
   END.

   RUN ProcessCLEANDBL.
   IF RETURN-VALUE <> "" THEN DO:
      UNDO CLEAN-PIN, RETURN RETURN-VALUE.
   END.

   /* IF WE REACHED THIS POINT THEN WE CAN:
            1) Flag him as DOUBLE,
            2) Empty his Word_Index, and
            3) Create a Double Relation         */

   FIND DOUBLES WHERE DOUBLES.PIN = PI_OrgPIN EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE DOUBLES THEN UNDO CLEAN-PIN, RETURN "ERR-DOUBLES".
   ASSIGN DOUBLES.IsUpdated = yes
          PL_Done = YES
          cReqBy = "User# " + TRIM(STRING(DOUBLES.User_No)).
   FIND USERS WHERE USERS.User_No = DOUBLES.User_No NO-LOCK NO-ERROR.
   IF AVAILABLE USERS THEN DO:
      cReqBy = USERS.User_ID.
   END.
   FIND PERSONS WHERE PERSONS.PIN = PI_OrgPIN EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE PERSONS THEN UNDO CLEAN-PIN, RETURN "ERR-PERSONS".
   ASSIGN PERSONS.Status_Code = "7"            /* DOUBLE */
          PERSONS.Status_Date = TODAY
          PERSONS.Word_index  = "".
   
   FIND RELATIONS WHERE RELATIONS.PIN    = PI_NewPIN 
                    AND RELATIONS.To_PIN = PI_OrgPIN NO-LOCK NO-ERROR.
   IF NOT AVAILABLE RELATIONS THEN DO:
       CREATE RELATIONS.
       ASSIGN RELATIONS.PIN = PI_NewPIN
           RELATIONS.To_PIN = PI_OrgPIN
           RELATIONS.Notes = "Decision of " + cReqBy + " - Executed on: " + STRING(TODAY, "99/99/9999").
   END.
   ELSE DO:
       ASSIGN RELATIONS.Notes = "Decision of " + cReqBy + " - Executed on: " + STRING(TODAY, "99/99/9999") +
                             CHR(10) + "Old Relation Existed [" + RELATIONS.Relation + "]" + 
                             (IF RELATIONS.Notes <> "" THEN (CHR(10) + RELATIONS.Notes) ELSE "").
   END.
   RELATIONS.Relation = "R".  /* Replaces Related PIN */
   FIND RELATIONS WHERE RELATIONS.PIN    = PI_OrgPIN 
                    AND RELATIONS.To_PIN = PI_NewPIN NO-LOCK NO-ERROR.
   IF NOT AVAILABLE RELATIONS THEN DO:
      CREATE RELATIONS.
      ASSIGN RELATIONS.PIN = PI_OrgPIN
          RELATIONS.To_PIN = PI_NewPIN
          RELATIONS.Notes = "Decision of " + cReqBy + " - Executed on: " + STRING(TODAY, "99/99/9999").
   END.
   ELSE DO:
       ASSIGN RELATIONS.Notes = "Decision of " + cReqBy + " - Executed on: " + STRING(TODAY, "99/99/9999") +
                             CHR(10) + "Old Relation Existed [" + RELATIONS.Relation + "]" + 
                             (IF RELATIONS.Notes <> "" THEN (CHR(10) + RELATIONS.Notes) ELSE "").
   END.
   RELATIONS.Relation = "D".       /* Double of Related PIN */
   IF LL_Debug THEN DO:
       ASSIGN LC_Msg = "*** ABORTED - DEBUGGER: ON ****".
       DISPLAY STREAM DblStream 
               LC_Msg   AT 15
          WITH FRAME DEBUG-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.
       UNDO CLEAN-PIN, RETURN "-DEBUGGER: ON-".
   END.   
END. /* TRANSACTION */
RETURN "".

PROCEDURE UpdateRICessions:
CESSION-PIN:
DO TRANSACTION 
    ON ERROR  UNDO CESSION-PIN,  RETURN "ERROR"
    ON ENDKEY UNDO CESSION-PIN,  RETURN "ERROR"
    ON STOP   UNDO CESSION-PIN,  RETURN "ERROR"
    ON QUIT   UNDO CESSION-PIN,  RETURN "ERROR":
    FOR EACH CESSION WHERE CESSION.Product   = INSURED.Product 
                       AND CESSION.Policy_No = INSURED.Policy_No
                       AND CESSION.PIN       = PI_OrgPIN NO-LOCK
        ON ERROR  UNDO CESSION-PIN,  RETURN "ERROR"
        ON ENDKEY UNDO CESSION-PIN,  RETURN "ERROR"
        ON STOP   UNDO CESSION-PIN,  RETURN "ERROR"
        ON QUIT   UNDO CESSION-PIN,  RETURN "ERROR":
        FIND B-CESSION WHERE RECID(B-CESSION) = RECID(CESSION) 
                       EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        IF NOT AVAILABLE B-CESSION THEN UNDO CESSION-PIN, RETURN "ERR-CESSION".
        ASSIGN B-CESSION.PIN = PI_NewPIN.
     END.
END.
RETURN "".
END PROCEDURE.

PROCEDURE ProcessCLEANDBL:
FOR EACH CLEANDBL WHERE CLEANDBL.PIN = PI_OrgPIN
    ON ERROR  UNDO ,  RETURN "CLEANDBL-ERROR"
    ON ENDKEY UNDO ,  RETURN "CLEANDBL-ERROR"
    ON STOP   UNDO ,  RETURN "CLEANDBL-ERROR"
    ON QUIT   UNDO ,  RETURN "CLEANDBL-ERROR":
    CASE CLEANDBL.TableName:
        WHEN "POLCOM" THEN DO:
            FIND POLCOM WHERE RECID(POLCOM) = CLEANDBL.RecordID EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
            IF NOT AVAILABLE POLCOM THEN UNDO, RETURN "POLCOM-ERROR".
            IF POLCOM.InsPIN = PI_OrgPIN THEN DO:
               POLCOM.InsPIN = PI_NewPIN.
            END.
            IF POLCOM.Acc_PIN = PI_OrgPIN THEN DO:
               ASSIGN POLCOM.Acc_PIN = PI_NewPIN
                      LI_Next = POLCOM.Acc_PIN_Seq.
               IF LI_Next > 0 AND
                  NUM-ENTRIES(LC_OrgAccList) >= LI_Next THEN DO:
                  ASSIGN POLCOM.Acc_PIN_Seq = INTEGER(ENTRY(LI_Next, LC_OrgAccList)).
               END.
               LI_Next = POLCOM.CC_Seq.
               IF LI_Next > 0 AND
                  NUM-ENTRIES(LC_OrgCCList) >= LI_Next THEN DO:
                  ASSIGN POLCOM.CC_Seq = INTEGER(ENTRY(LI_Next, LC_OrgCCList)).
               END.
            END.
        END.
        WHEN "SUBFYL" THEN DO:
            FIND SUBFYL WHERE RECID(SUBFYL) = CLEANDBL.RecordID EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
            IF NOT AVAILABLE SUBFYL THEN UNDO, RETURN "SUBFYL-ERROR".
            IF SUBFYL.Acc_PIN = PI_OrgPIN THEN DO:
                ASSIGN SUBFYL.Acc_PIN = PI_NewPIN.
                CASE SUBFYL.Pay_Mode:
                     WHEN "A" THEN DO:              /* Adjust A/c no. */
                        IF SUBFYL.Acc_PIN_Seq > 0 AND
                           NUM-ENTRIES(LC_OrgAccList) >= SUBFYL.Acc_PIN_Seq THEN
                           ASSIGN SUBFYL.Acc_PIN_Seq = INTEGER(ENTRY(SUBFYL.Acc_PIN_Seq, LC_OrgAccList)).
                      END.
                     WHEN "K" THEN DO:              /* Adjust C/C no. */
                        IF SUBFYL.CC_Seq > 0 AND
                           NUM-ENTRIES(LC_OrgCCList) >= SUBFYL.CC_Seq THEN
                           ASSIGN SUBFYL.CC_Seq = INTEGER(ENTRY(SUBFYL.CC_Seq, LC_OrgCCList)).
                      END.
                     WHEN "B" THEN DO:              /* Adjust Bank Branch no. */
                      END.
                END CASE.
            END.
            /* Go Back and Correct POLCOM.Acc_PIN and Acc_PIN_Seq */
            FIND POLCOM WHERE POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo 
                        EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
            IF NOT AVAILABLE POLCOM AND 
               LOCKED POLCOM THEN UNDO, RETURN "SUBFYL-ERROR-NO-POLCOM".
            IF POLCOM.Acc_PIN = PI_OrgPIN THEN DO:
               ASSIGN POLCOM.Acc_PIN = PI_NewPIN
                      LI_Next = POLCOM.Acc_PIN_Seq.
               IF LI_Next > 0 AND
                  NUM-ENTRIES(LC_OrgAccList) >= LI_Next THEN DO:
                  ASSIGN POLCOM.Acc_PIN_Seq = INTEGER(ENTRY(LI_Next, LC_OrgAccList)).
               END.
               LI_Next = POLCOM.CC_Seq.
               IF LI_Next > 0 AND
                  NUM-ENTRIES(LC_OrgCCList) >= LI_Next THEN DO:
                  ASSIGN POLCOM.CC_Seq = INTEGER(ENTRY(LI_Next, LC_OrgCCList)).
               END.
            END.
        END.
        WHEN "CFLOWTRN" THEN DO:
            {util\ChangePINandSeq.i CFLOWTRN CFLOWTRN.PIN CFLOWTRN.PIN_Seq}
        END.
        WHEN "CFLOWSTL" THEN DO:
            {util\ChangePINandSeq.i CFLOWSTL CFLOWSTL.AccPIN CFLOWSTL.AccPIN_Seq}
        END.
        WHEN "ALPCOM" THEN DO:
            {util\ChangePIN.i ALPCOM ALPCOM.SrcPIN}
        END.
        WHEN "ARRHES" THEN DO:
            {util\ChangePIN.i ARRHES ARRHES.PIN}
        END.
        WHEN "HOSPITAL" THEN DO:
            FIND HOSPITAL WHERE RECID(HOSPITAL) = CLEANDBL.RecordID EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
            IF NOT AVAILABLE ALPCOM THEN UNDO, RETURN "HOSPITAL-ERROR".
            IF HOSPITAL.DoctorPIN = PI_OrgPIN THEN DO:
                ASSIGN HOSPITAL.DoctorPIN = PI_NewPIN.
            END.
            IF HOSPITAL.MedComPIN = PI_OrgPIN THEN DO:
                ASSIGN HOSPITAL.MedComPIN = PI_NewPIN.
            END.      
        END.
        WHEN "ACCREPDET" THEN DO:
            {util\ChangePIN.i ACCREPDET ACCREPDET.PIN}
        END.
        WHEN "CLMAHDR" THEN DO:
            {util\ChangePIN.i CLMAHDR CLMAHDR.HCPPIN}
        END.
        WHEN "GRHCPDET" THEN DO:
            {util\ChangePIN.i GRHCPDET GRHCPDET.HCP-PIN}
        END.
        WHEN "GROUPS" THEN DO:
            {util\ChangePINandSeq.i GROUPS GROUPS.Acc_PIN GROUPS.Acc_PIN_Seq}
        END.
        WHEN "GRPAUTH" THEN DO:
            {util\ChangePIN.i GRPAUTH GRPAUTH.PIN}
        END.
        WHEN "GRPSUB" THEN DO:
            {util\ChangePIN.i GRPSUB GRPSUB.Acc_PIN}
        END.
        WHEN "MEDEST" THEN DO:
            {util\ChangePIN.i MEDEST MEDEST.PIN}
        END.
        WHEN "ORDMFEE" THEN DO:
            {util\ChangePIN.i ORDMFEE ORDMFEE.PIN}
        END.
        WHEN "ORDPLACE" THEN DO:
            {util\ChangePIN.i ORDPLACE ORDPLACE.PIN}
        END.
        WHEN "RISECRES" THEN DO:
            {util\ChangePIN.i RISECRES RISECRES.PIN}
        END.
        WHEN "TSECSUM" THEN DO:
            {util\ChangePIN.i TSECSUM TSECSUM.PIN}
        END.
/*         WHEN "UWQANSWER" THEN DO:                       */
/*             {util\ChangePIN.i UWQANSWER UWQANSWER.PIN}  */
/*         END.                                            */
    END CASE.
END.
RETURN "".
END PROCEDURE.

