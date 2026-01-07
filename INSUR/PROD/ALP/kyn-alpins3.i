DEFINE {1} SHARED TEMP-TABLE T-ALPINS3      NO-UNDO LIKE ALPINS
FIELD ADD_SUBR          AS DEC  FORMAT ">>>9.99"
FIELD ADD_SUBRYR        AS INT
FIELD DTH_SUBR          AS DEC  FORMAT ">>>9.99"
FIELD PTD_SUBR          AS DEC  FORMAT ">>>9.99"
FIELD ACC_SUBR          AS DEC  FORMAT ">>>9.99"
FIELD WAR_SUBR          AS DEC  FORMAT ">>>9.99"
                                                    
/*FIELD TRMP_PIN          AS INT  FORMAT ">>>>>>>9"
FIELD TRMP_PRD          AS INT  FORMAT ">9"
FIELD TRMP_SIAmt        AS DEC
FIELD TRMP_SARAmt       AS DEC
FIELD TRMP_AnlPrm       AS DEC
FIELD TRMP_FRQPrm       AS DEC
FIELD TRMP_AgeCmpMth    AS CHAR*/
                                   
FIELD TRMP_CVRDTHPTD    AS CHAR
FIELD TRMP_SIAmt        AS DEC
FIELD TRMP_SARAmt       AS DEC.
