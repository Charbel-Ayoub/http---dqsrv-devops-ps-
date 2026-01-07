DEFINE {1} SHARED TEMP-TABLE T-PRODFUND NO-UNDO LIKE PRODFUND
       FIELD FundOpt   as char              FORMAT "X(1)"
       FIELD FundType  AS CHAR LABEL "Type" FORMAT "X(1)"
       FIELD FundShare AS DEC LABEL "Share %" FORMAT ">>9.99 %"
       FIELD FundDesc  AS CHAR LABEL "Fund Name" FORMAT "X(60)"
       FIELD LocalFund AS LOG LABEL "Local" FORMAT "yes/no"
       FIELD Cur_Code AS CHAR LABEL "C/Y" FORMAT "99"
       FIELD Cur_Short AS CHAR LABEL "C/Y" FORMAT "XXXX"
       FIELD Cur_Desc AS CHAR LABEL "C/Y Desc" FORMAT "X(40)"
       FIELD Nbr_Dec AS INT LABEL "#Dec" FORMAT "9"
       FIELD CalCode AS CHAR LABEL "Cal" FORMAT "99"
       .
