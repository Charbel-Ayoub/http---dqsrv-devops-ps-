def input parameter pc_prod as char no-undo.
def input parameter pi_str  as int  no-undo.
def input parameter pc_cur  as char no-undo.

DEF VAR LC_WORK AS CHAR NO-UNDO.
DEF VAR LC_FILE AS CHAR NO-UNDO.
DEF VAR LC_LIST AS CHAR NO-UNDO.

DEF VAR LI_I    AS INT  NO-UNDO.

DEF VAR LR_RAW  AS RAW  NO-UNDO.

/*DEF SHARED TEMP-TABLE T-QXRATES no-undo LIKE QXRATES.
DEF SHARED TEMP-TABLE T-QXTABLE no-undo LIKE QXTABLE.*/

{INSUR\PROD\ALPSTR.I "SHARED"}


DEF TEMP-TABLE T-RAW NO-UNDO
    FIELD F_RAW AS RAW.
FOR EACH T-STRALP:
    DELETE T-STRALP.
END.
    /*RUN LIB\GETPARAM.P("_SYSTEM.INI","_PROD_STRATEGY", OUTPUT LC_WORK).
    LC_FILE = "StaticData\T-" + pc_prod + "-" + string(pi_str) + "-" + pc_cur + "-" + lc_work + ".d".*/
    /*
    IF SEARCH(LC_FILE) <> ? THEN DO:
       INPUT FROM VALUE(LC_FILE).
       REPEAT:
          CREATE T-RAW.
          IMPORT T-RAW.F_RAW.
          
          CREATE T-STRALP.
          RAW-TRANSFER T-RAW.F_RAW TO T-STRALP.
          DELETE T-RAW.
          RELEASE T-STRALP.       
       END.
       INPUT CLOSE.
    END.
    ELSE DO:
    */
       CREATE T-STRALP.
       ASSIGN T-STRALP.Product = pc_prod
              T-STRALP.Str_No  = pi_str
              T-STRALP.LstCur  = pc_cur.
       RELEASE T-STRALP.
       RUN INSUR\PROD\ALPFILLSTR.P.
       IF RETURN-VALUE <> "" THEN RETURN "Could Not Get Product Strategy".
       /*OUTPUT TO VALUE(LC_FILE).
       FOR EACH T-STRALP NO-LOCK:
           RAW-TRANSFER T-STRALP TO LR_RAW.
           EXPORT LR_RAW.
       END.
       OUTPUT CLOSE.*/
    /*END.*/
    FIND FIRST T-STRALP NO-LOCK NO-ERROR.
    /*IF AVAILABLE T-STRALP THEN DO:
       /*RUN LIB\GETPARAM.P("_SYSTEM.INI","_RATE_STRATEGY", OUTPUT LC_WORK).*/
       LC_LIST = "1,2,3,5,A".
       RUN FILL_QX_T.
       RUN FILL_QX_R.
    END.*/
RETURN "".
/*
PROCEDURE FILL_QX_T:
       /*
       LC_FILE = "StaticData\QT-" + T-STRALP.QXDXRATETBL  + "-" + lc_work + ".d".
       IF SEARCH(LC_FILE) <> ? THEN DO:
          INPUT FROM VALUE(LC_FILE).
          REPEAT:
             CREATE T-RAW.
             IMPORT T-RAW.F_RAW.
             
             CREATE T-QXTABLE.
             RAW-TRANSFER T-RAW.F_RAW TO T-QXTABLE.
             DELETE T-RAW.
             RELEASE T-QXTABLE.
          END.
          INPUT CLOSE.
       END.
       ELSE DO:
          OUTPUT TO VALUE(LC_FILE).
       */
       FOR EACH T-QXTABLE:
           DELETE T-QXTABLE.
       END.
          DO LI_I = 1 TO NUM-ENTRIES(LC_LIST):
              FOR EACH QXTABLE FIELD (QXCode QXTable QXType QXGender QXFemaleAge QXFemaleLoading QXMinAge)
                               WHERE QXTABLE.QXCODE = ENTRY(LI_I,LC_LIST)
                                 AND QXTABLE.QXTABLE = T-STRALP.QXDXRATETBL NO-LOCK:
                    CREATE T-QXTABLE.
                    ASSIGN T-QXTABLE.QXCode             = QXTABLE.QXCode
                           T-QXTABLE.QXTable            = QXTABLE.QXTable
                           T-QXTABLE.QXType             = QXTABLE.QXType
                           T-QXTABLE.QXGender           = QXTABLE.QXGender
                           T-QXTABLE.QXFemaleAge        = QXTABLE.QXFemaleAge
                           T-QXTABLE.QXFemaleLoading    = QXTABLE.QXFemaleLoading
                           T-QXTABLE.QXMinAge           = QXTABLE.QXMinAge
                           .
                    /*RAW-TRANSFER T-QXTABLE TO LR_RAW.
                    EXPORT LR_RAW.*/
                    RELEASE T-QXTABLE.
              END.
          END.
          /*OUTPUT CLOSE.
       END. */
END PROCEDURE.

PROCEDURE FILL_QX_R:
       /*
       LC_FILE = "StaticData\QR-" + T-STRALP.QXDXRATETBL  + "-" + lc_work + ".d".
       IF SEARCH(LC_FILE) <> ? THEN DO:
          INPUT FROM VALUE(LC_FILE).
          REPEAT:
             CREATE T-RAW.
             IMPORT T-RAW.F_RAW.
             
             CREATE T-QXRATES.
             RAW-TRANSFER T-RAW.F_RAW TO T-QXRATES.
             DELETE T-RAW.
             RELEASE T-QXRATES.
          END.
          INPUT CLOSE.
       END.
       ELSE DO:
          OUTPUT TO VALUE(LC_FILE).
          */
    FOR EACH T-QXRATES:
        DELETE T-QXRATES.
    END.
          DO LI_I = 1 TO NUM-ENTRIES(LC_LIST):
              FOR EACH QXRATES FIELD (QX_Code QX_Table QX_Age QX_Gender QX_RATES)
                               WHERE QXRATES.QX_CODE = ENTRY(LI_I,LC_LIST)
                                 AND QXRATES.QX_TABLE = T-STRALP.QXDXRATETBL NO-LOCK:
                    CREATE T-QXRATES.
                    ASSIGN T-QXRATES.QX_Code   = QXRATES.QX_Code
                           T-QXRATES.QX_Table  = QXRATES.QX_Table
                           T-QXRATES.QX_Age    = QXRATES.QX_Age
                           T-QXRATES.QX_Gender = QXRATES.QX_Gender
                           T-QXRATES.QX_Rates  = QXRATES.QX_Rates.
                    /*RAW-TRANSFER T-QXRATES TO LR_RAW.
                    EXPORT LR_RAW.*/
                    RELEASE T-QXRATES.
              END.
          /*END.
          OUTPUT CLOSE.*/
       END.
END PROCEDURE.
*/
