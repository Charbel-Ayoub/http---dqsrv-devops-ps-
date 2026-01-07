/*------------------------------------------------------------------------
         File: acc\reports\MedgulfCk.p
  Description: Print Medgulf Check
       Author: 
 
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
&SCOPED-DEFINE PROG_NAME    "Snack.P"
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
DEF VAR LI_User         LIKE USERS.User_No  LABEL "User" NO-UNDO.
DEF VAR LI_Station      AS INT                      NO-UNDO.
DEF VAR LI_DocNo        AS INT                      NO-UNDO.
DEF VAR LC_Work         AS CHAR     NO-UNDO.

DEF VAR LC_PINDESC      AS  CHAR    NO-UNDO.
DEF VAR LC_WORDING      AS  CHAR    NO-UNDO.
DEF VAR LC_WORDING1     AS  CHAR    NO-UNDO.
DEF VAR LC_WORDING2     AS  CHAR    NO-UNDO.
DEF VAR LC_EXP          AS  CHAR    NO-UNDO.
DEF VAR LC_EXP1         AS  CHAR    NO-UNDO.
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
DEF VAR LC_CheckNo      AS  CHAR    NO-UNDO.
DEF VAR LI_Stno         AS  INT     NO-UNDO.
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

/*for each cflowtrn where CFLOWTRN.CFMODE = "K" AND CFLOWTRN.CFTYPE = "O" no-lock:
 *     create t-checks.
 *     assign T-CFYear   = cflowtrn.cfyear
 *            T-CFDocNo  = cflowtrn.cfdocno.
 * end.*/

ASSIGN LI_User     = GI_UserNo
       LI_Stno     = INTEGER(GC_Station)
       LL_PrintDoc = no
       LI_Length   = 58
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


{acc\reports\paydet.i}

PROCEDURE PrintChecks:
DEF VAR LC_Filter       AS CHAR    NO-UNDO.
DEF VAR LC_Program      AS CHAR    NO-UNDO.

/*   ASSIGN LC_Program = GetProgram({&REP_LIB}, GL_Develop) 
           LC_Filter  = "DOCDET.DocType = " + '"CK"' + 
                        " AND DOCDET.Pol_SerNo = " + TRIM(STRING(LI_Stno,">>9")).
    IF GL_Develop OR GC_UserID = "Nabil" THEN DO:
       MESSAGE "Printing From:" SKIP(1)
               " - Library:" LC_Program SKIP
               " - Filter:"  LC_Filter. */
    ASSIGN LC_Program = GetProgram("acc\reports\accrep.prl", GL_Develop)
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
                           "SnaCheck",       /* Report Name */
                           "Checks Printing...",
                           "O",           /* Override Filter */
                           LC_Filter,     /* Filter */
                           "",            /* Parameters */
                           0).            /* #Copies */
    END.
RETURN "".
END PROCEDURE.
