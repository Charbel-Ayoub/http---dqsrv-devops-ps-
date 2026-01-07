DEF {1} SHARED TEMP-TABLE T-STA-PARAM NO-UNDO
FIELD STA_Type           AS CHAR    /* Statistic Type */
FIELD TheDate            AS DATE    /* AS OF */
FIELD Product            AS CHAR    /* List of Product */  
FIELD This_Year          AS LOG
FIELD TERM_Life          AS CHAR    /* A - All, T - Term Life, N - Non Term Life*/ 
FIELD Cnt_Pay_FRQ        AS CHAR    /* * - ALL, FRQ Code*/ . 
