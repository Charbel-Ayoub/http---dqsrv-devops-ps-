/*------------------------------------------------------------------------
         File: acc\reports\NisrCk.p
  Description: Print Nisr Check
       Author: Nabil Salloum
 
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\GetProg.i}

/* ************************ DEFINE REPORT HERE  *********************** */
&SCOPED-DEFINE REP_NAME     "CHECKP"
&SCOPED-DEFINE REP_DESC     "Print Check"
&SCOPED-DEFINE REP_TABLE    CFLOWDET
&SCOPED-DEFINE REP_SCOPE    R           /* Table */
&SCOPED-DEFINE REP_TYPE     "1"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   0
&SCOPED-DEFINE PAGE_LENGTH  0
&SCOPED-DEFINE PATH_NAME    "reports\"
&SCOPED-DEFINE PROG_NAME    "NisrCk.P"
&SCOPED-DEFINE REP_TEMP     ""
&SCOPED-DEFINE REP_LIB      "acc\reports\AccRep.prl"

{INCL\MAKEREP.I}

/* Local Variable Definitions ---                                       */
DEF VAR LC_RepLib       AS CHAR NO-UNDO.
DEF VAR LC_RepName      AS CHAR NO-UNDO.
DEF VAR LC_Filter       AS CHAR NO-UNDO.
DEF VAR LC_FilterType   AS CHAR NO-UNDO.
DEF VAR LC_Title        AS CHAR NO-UNDO.
DEF VAR LC_OtherParameters AS CHAR NO-UNDO.
DEF VAR LI_Copies       AS INT  NO-UNDO.

/* Check Printing Variables */
DEF VAR LI_Nbr          AS INT                      NO-UNDO.
DEF VAR LD_Date         AS DATE FORMAT "99/99/9999" NO-UNDO.
DEF VAR LI_User         LIKE USERS.User_No  LABEL "User" NO-UNDO.
DEF VAR LC_NewCntr      AS CHAR                     NO-UNDO.
DEF VAR LI_Station      AS INT                      NO-UNDO.
DEF VAR LI_DocNo        AS INT                      NO-UNDO.
DEF VAR LC_Work         AS CHAR     NO-UNDO.

DEF VAR LC_PINDESC      AS  CHAR    NO-UNDO.
DEF VAR LC_WORDING      AS  CHAR    NO-UNDO.
DEF VAR LC_WORDING1     AS  CHAR    NO-UNDO.
DEF VAR LC_WORDING2     AS  CHAR    NO-UNDO.
DEF VAR LC_EXP          AS  CHAR    NO-UNDO.
DEF VAR LC_EXP1         AS  CHAR    NO-UNDO.
DEF VAR LC_EXP2         AS  CHAR    NO-UNDO.
DEF VAR LC_EXP3         AS  CHAR    NO-UNDO.
DEF VAR LC_EXP4         AS  CHAR    NO-UNDO.
DEF VAR LC_EXP5         AS  CHAR    NO-UNDO.
DEF VAR LC_EXP6         AS  CHAR    NO-UNDO.
DEF VAR LC_EXP7         AS  CHAR    NO-UNDO.
DEF VAR LC_EXP8         AS  CHAR    NO-UNDO.
DEF VAR LC_EXP9         AS  CHAR    NO-UNDO.
DEF VAR LC_EXP10        AS  CHAR    NO-UNDO.
DEF VAR LC_BANK         AS  CHAR    NO-UNDO.
def var lc_fcy          as  char    no-undo.
DEF VAR LC_FCAMT        AS  CHAR    NO-UNDO.
DEF VAR LC_AMOUNT       AS  CHAR    NO-UNDO.
DEF VAR LD_TOTAL        AS  DEC     NO-UNDO.
DEF VAR LI_LINE-COUNTER AS  INT     NO-UNDO.
DEF VAR LC_GLACC        AS  CHAR    NO-UNDO.
DEF VAR LC_GLDESC       AS  CHAR    NO-UNDO.
DEF VAR LC_DEBIT        AS  CHAR    NO-UNDO.
DEF VAR LC_CREDIT       AS  CHAR    NO-UNDO.

DEF VAR i               AS  INT     NO-UNDO.
DEF VAR LI_CheckNo      AS  INT     NO-UNDO.
DEF VAR LI_Stno         AS  INT     NO-UNDO.
DEF VAR iSeq            AS  INT     NO-UNDO.
DEF VAR LL_PrintDoc     AS  LOG     NO-UNDO.
DEF VAR LI_Length       AS  INT     NO-UNDO.
DEF VAR LI_NLines       AS  INT     NO-UNDO.
DEF VAR LC_Items        AS  CHAR    NO-UNDO.
DEF VAR LL_Before       AS  LOG     NO-UNDO.
DEF VAR LL_Work         AS  LOG     NO-UNDO.

DEF BUFFER     B-DOCDET FOR  DOCDET.
DEF TEMP-TABLE T-DOCDET LIKE DOCDET.
DEF SHARED TEMP-TABLE T-CHECKS
    FIELD T-CFYear   LIKE CFLOWDET.CFYear 
    FIELD T-CFDocNo  LIKE CFLOWDET.CFDocNo 
    FIELD T-CFSeq    LIKE CFLOWDET.CFSeq.
DEF STREAM X-STREAM.

ASSIGN LI_User     = GI_UserNo
       LI_Stno     = INTEGER(GC_Station)
       LD_Date     = TODAY
       LL_PrintDoc = no
       LI_Length   = 90
       LL_Before   = yes.

RUN CleanDocDet.
IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
RUN PrepareCheck.
IF RETURN-VALUE <> "" THEN RETURN "ERROR".
RUN CopyDocDet.
RUN PrintChecks.
ASSIGN LL_Work = NOT GL_Develop
       LL_Before = no.

IF GL_Develop THEN DO:
   MESSAGE "Developer Option" SKIP(1)
           "Would you to Keep Records on file?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   LL_Work = NOT LL_Work.
END.
IF LL_Work THEN
   RUN CleanDocDet.
RETURN "".


PROCEDURE PrepareCheck:
    
    FOR EACH T-CHECKS NO-LOCK,
        EACH CFLOWDET WHERE CFLOWDET.CFYear  = T-CHECKS.T-CFYear
                        AND CFLOWDET.CFDocNo = T-CHECKS.T-CFDocNo
                        AND CFLOWDET.CFSeq   = T-CHECKS.T-CFSeq NO-LOCK,
        EACH CURRENCY OF CFLOWDET NO-LOCK:
        
        ASSIGN LC_Work    = STRING(CFLOWDET.CFDocNo,"99999999999")
               LI_Station = INTEGER(SUBSTR(LC_Work,1,4))
               LI_DocNo   = INTEGER(SUBSTR(LC_Work,5))
               LI_CheckNo = INTEGER(CFLOWDET.ChkNo)
               iSeq       = iSeq + 1
               LC_PINDESC = REPLACE(CFLOWDET.Drawer, "|", "/").
        RUN lib\DecTaWrd.P(ABSOLUTE(CFLOWDET.CheckAmt), OUTPUT LC_WORDING).
        Assign lc_Wording = REPLACE(LC_Wording, "#", " " + CURRENCY.Cur_ADesc + " ").
        LC_WORDING = "ÝÞØ " + LC_WORDING.
        IF LENGTH(LC_WORDING) > LI_Length THEN DO:
            RUN lib\StringCut.p (LI_Length , INPUT-OUTPUT LC_Wording).
            ASSIGN LC_WORDING1 = ENTRY(1, LC_WORDING, "|")
                   LC_WORDING2 = ENTRY(2, LC_WORDING, "|").
        END.
        ELSE DO :
             ASSIGN LC_WORDING1 = LC_WORDING
                    LC_WORDING2 = "".                   
        END.
        ASSIGN LC_Work    = STRING(CFLOWDET.CFDocNo,"99999999999")
               LI_Station = INTEGER(SUBSTR(LC_Work,1,4))
               LI_DocNo   = INTEGER(SUBSTR(LC_Work,5)).
        FIND FIRST GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = STRING(CFLOWDET.CFYear,"9999") 
                              AND GLDOCHDR.Station_No  = LI_Station 
                              AND GLDOCHDR.Doc_No      = LI_DocNo NO-LOCK NO-ERROR.
        ASSIGN LC_Exp = (IF AVAILABLE GLDOCHDR THEN GLDOCHDR.Doc_Desc ELSE "")
               LC_EXP  = REPLACE(LC_EXP, (chr(13)), " ")
               LC_EXP  = REPLACE(LC_EXP, (chr(10)), " ")      
               LC_Exp1 = LC_Exp
               LI_NLines = NUM-ENTRIES(LC_Exp, "|").

        IF LENGTH(LC_exp) > LI_Length THEN DO:        
           RUN lib\StringCut.p (LI_Length, INPUT-OUTPUT LC_Exp).
           ASSIGN lc_exp1 = ENTRY(1, LC_Exp, "|")
                  lc_exp2 = "".
           IF LI_NLines >= 2 THEN LC_Exp2 = ENTRY(2, LC_Exp, "|").
        END.
        
        FIND PERSONS WHERE PERSONS.PIN = CFLOWDET.drawee NO-LOCK NO-ERROR.
        ASSIGN LC_Bank  = (IF AVAILABLE PERSONS 
                              THEN REPLACE(PERSONS.FirstName, "|", "/")
                              ELSE "")
               LC_Items = (CURRENCY.Cur_Short                                         + "|" +
                              STRING(ABSOLUTE(CFLOWDET.CheckAmt), "***,***,**9.999")   + "|" +
                              ("Document# " + STRING(CFLOWDET.CFYear, "9999") + "/" +
                                              STRING(LI_Station, "9999") + "-" +
                                              STRING(LI_DocNo, "9999999"))            + "|" +
                              "Check No: " + TRIM(STRING(LI_CheckNo,">>>>>>>>9"))     + "|" +
                              STRING(CFLOWDET.ChkDate, "99/99/9999")).

        RUN CreateDocDet ("CKB", "HDR", 1,
                          LC_Items,
                          LC_PinDesc,
                          LC_Wording1,
                          LC_Wording2,
                          "AMMAN",
                          LC_Bank).

        RUN CreateDocDet ("ST", STRING(CFLOWDET.CFYear, "9999"), LI_Station,
                          "",
                          STRING(CFLOWDET.CFYear, "9999"),
                          "Doc Station No","","","").

        RUN CreateDocDet ("DOC", STRING(CFLOWDET.CFYear, "9999"), LI_DocNo,
                          "",
                          STRING(CFLOWDET.CFYear, "9999"),
                          "Doc No","","","").

        IF LL_PrintDoc THEN DO:
           ASSIGN LI_LINE-COUNTER = 0. 
                  LD_TOTAL = 0.
           FOR EACH GLDOCDET  WHERE GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
                                AND GLDOCDET.Station_No  = GLDOCHDR.Station_No
                                AND GLDOCDET.Doc_No      = GLDOCHDR.Doc_No NO-LOCK,
               EACH CHART    WHERE CHART.GL_NO = GLDOCDET.GL_NO NO-LOCK:
                
               LI_LINE-COUNTER = LI_LINE-COUNTER + 1.
            
               IF LI_LINE-COUNTER < 5 THEN DO :
                  RUN lib\GetCYdes.p (GLDOCDET.org_cur, no, OUTPUT LC_FCY).
                  ASSIGN LC_FCY   = ENTRY(2,LC_FCY).
                         LC_FCAMT = STRING (ABSOLUTE(GLDOCDET.OC_AMOUNT),">>>>>>>>9.99<").
                  IF GLDOCDET.FC_Amount > 0 THEN 
                     ASSIGN LC_DEBIT = " "
                            LC_CREDIT = TRIM(STRING(ABSOLUTE(GLDOCDET.LC_AMOUNT),">>>>>>>>>>>9.99<")).
                  ELSE 
                     ASSIGN LC_CREDIT = " "
                            LC_DEBIT  = TRIM(STRING(ABSOLUTE(GLDOCDET.LC_AMOUNT),">>>>>>>>>>>9.99<")).
                  IF GLDOCDET.Third_Party THEN DO:
                     LC_GLACC = STRING(GLDOCDET.PIN, ">>>>>>>9") + "-" + STRING(GLDOCDET.PIN_Seq,"99").
                     FIND ACCOUNTS WHERE ACCOUNTS.PIN = GLDOCDET.PIN 
                                     AND ACCOUNTS.PIN_Seq = GLDOCDET.PIN_Seq NO-LOCK NO-ERROR.
                     IF AVAILABLE ACCOUNTS THEN LC_GLDESC = ACCOUNTS.Acc_Name.
                                           ELSE LC_GLDESC= "".
                  END.
                  ELSE DO:
                     ASSIGN LC_GLDESC = CHART.GL_Desc
                            LC_GLACC  = STRING(GLDOCDET.GL_No,"99-999-99.99").                                
                  END.
                  RUN CreateDocDet ("CKX", "DOC", LI_LINE-COUNTER, 
                                    LC_GLAcc,
                                    LC_GLDesc,
                                    LC_FCY,
                                    LC_FCAmt,
                                    LC_Debit,
                                    LC_Credit).
               END. /* IF LI_LINE-COUNTER */
            
               IF LI_LINE-COUNTER = 5 THEN LC_EXP1 = "...".
                                      ELSE LC_EXP1 = "".
               IF GLDOCDET.FC_Amount < 0 THEN
                  ASSIGN LD_TOTAL  = ABSOLUTE(GLDOCDET.LC_AMOUNT) + LD_TOTAL.
           END.  /* FOR EACH GLDOCDET */

           RUN CreateDocDet ("CKZ", "TOT", 1, 
                             LC_Exp1,
                             "ãÌãæÚ:",
                             TRIM(STRING(LD_TOTAL,">>>,>>>,>>>,>>9.99<")),
                             "", "", "").
        END. /* Document Printing */
        
        ASSIGN lc_exp1 = lc_exp  lc_exp2 = ""  lc_exp3 = ""  lc_exp4 = "" 
               lc_exp5 = ""      lc_exp6 = ""  lc_exp7 = ""  lc_exp8 = "" 
               lc_exp9 = ""      lc_exp10 = "" 
               lc_exp = GLDOCHDR.Doc_Desc
               LC_EXP = REPLACE(LC_EXP, (chr(13)), " ")
               LC_EXP = REPLACE(LC_EXP, (chr(10)), " ").

     /* DO i = 1 TO LI_NLines: 
           RUN CreateDocDet ("CKD", "DTL", i, 
                             ENTRY(i, LC_Exp, "|"),
                             "", "", "", "", "").
        END. */

        RUN CreateDocDet ("CKD", "DTL", 1, 
                             LC_Exp,
                             "", "", "", "", "").
        
    END. /* cflowdet */
END PROCEDURE.

PROCEDURE CreateDocDet:
DEF INPUT  PARAMETER PC_Section  AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_DetType  AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PI_SeqNo    AS INT  NO-UNDO.
DEF INPUT  PARAMETER PC_Field1   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field2   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field3   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field4   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field5   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field6   AS CHAR NO-UNDO.

   CREATE T-DOCDET.
   ASSIGN T-DOCDET.DocType     = "CK"
          T-DOCDET.Pol_SerNo   = LI_Stno
          T-DOCDET.Sub_SerNo   = LI_CheckNo
          T-DOCDET.Det_Section = PC_Section
          T-DOCDET.Det_Seq     = PI_SeqNo
          T-DOCDET.Det_Type    = PC_DetType
          T-DOCDET.Det_Fld1    = PC_Field1
          T-DOCDET.Det_Fld2    = PC_Field2
          T-DOCDET.Det_Fld3    = PC_Field3
          T-DOCDET.Det_Fld4    = PC_Field4
          T-DOCDET.Det_Fld5    = PC_Field5
          T-DOCDET.Det_Fld6    = PC_Field6.
RETURN "".
END PROCEDURE.

PROCEDURE CopyDocDet:
   FOR EACH T-DOCDET NO-LOCK:
       CREATE DOCDET.
       BUFFER-COPY T-DOCDET
                TO   DOCDET.
   END.

   /* DUMP FOR TESTING */
   IF GL_Develop THEN DO:
      OUTPUT STREAM X-STREAM TO VALUE(GC_Dir + "DocDetK.d").
      FOR EACH T-DOCDET NO-LOCK:
          EXPORT STREAM X-STREAM T-DOCDET.
      END.
      OUTPUT STREAM X-STREAM CLOSE.
   END.
   
RETURN "".
END PROCEDURE.

PROCEDURE CleanDocDet:
   FOR EACH DOCDET WHERE DOCDET.DocType     = "CK"
                     AND DOCDET.Pol_SerNo   = LI_Stno NO-LOCK:
       FIND B-DOCDET WHERE RECID(B-DOCDET) = RECID(DOCDET) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF AVAILABLE B-DOCDET THEN DO:
          DELETE B-DOCDET.
       END.
       ELSE DO:
          IF LL_Before THEN DO:
             MESSAGE "Could Not Clean Checks of Station" LI_Stno SKIP(1)
                VIEW-AS ALERT-BOX ERROR.
             RETURN "ERROR".
          END.
       END.
   END.
RETURN "".
END PROCEDURE.

PROCEDURE PrintChecks:
DEF VAR LC_Filter       AS CHAR    NO-UNDO.
DEF VAR LC_Program      AS CHAR    NO-UNDO.

    ASSIGN LC_Program = GetProgram({&REP_LIB}, GL_Develop)
           LC_Filter  = "DOCDET.DocType = " + '"CK"' + 
                        " AND DOCDET.Pol_SerNo = " + TRIM(STRING(LI_Stno,">>9")).
    IF GL_Develop OR GC_UserID = "Nabil" THEN DO:
       MESSAGE "Printing From:" SKIP(1)
               " - Library:" LC_Program SKIP
               " - Filter:"  LC_Filter. 
    END.
    /* Call Report Engine Here */
    IF GL_NetWork THEN DO: 
       RUN util\R-Print.w (LC_Program,    /* Library Name */
                           "Check",       /* Report Name */
                           "Checks Printing...",
                           "O",           /* Override Filter */
                           LC_Filter,     /* Filter */
                           "",            /* Parameters */
                           0).            /* #Copies */
    END.
RETURN "".
END PROCEDURE.
