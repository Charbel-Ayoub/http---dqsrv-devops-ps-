
DEF {1} {2} TEMP-TABLE T-BONDS NO-UNDO
    FIELD PIN           AS INT 
    FIELD BondProd      AS CHAR
    FIELD BondPolNo     AS CHAR
    FIELD BondRef       AS CHAR
    FIELD Cur           AS CHAR
    FIELD ExtractDate   AS DATE
    FIELD IssueDate     AS DATE
    FIELD PrintDate     AS DATE
    FIELD EffectiveDate AS DATE
    FIELD MaturityDate  AS DATE
    FIELD Premium       AS DEC
    FIELD BondRate      AS DEC /*bond pct*/
    FIELD InitialAmt    AS DEC
    FIELD FutureAmt     AS DEC
    FIELD BondStatus    AS CHAR
    FIELD StatusDate    AS DATE
    FIELD Sequence      AS INT
    FIELD BondSAMT      AS DEC
    FIELD BondRANT      AS DEC
    FIELD POL_SERNO     AS INT
    FIELD nOTES         AS CHAR.

DEF {1} {2} TEMP-TABLE T-BNDTRNS NO-UNDO
    FIELD PIN           AS INT 
    FIELD BondRef       AS CHAR.
