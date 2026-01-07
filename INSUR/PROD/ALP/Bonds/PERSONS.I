DEFINE TEMP-TABLE T-PERSONS NO-UNDO 
          FIELD PR_IDNO         AS CHAR  FORMAT "X(7)"
          FIELD PR_FAMILY       AS CHAR  FORMAT "X(30)"
          FIELD PR_FATHER       AS CHAR  FORMAT "X(15)"
          FIELD PR_FIRST        AS CHAR  FORMAT "X(15)"
          FIELD PR_TITLE        AS CHAR  FORMAT "X(4)"
          FIELD PR_SEX          AS CHAR  FORMAT "X(1)"
          FIELD PR_DOB          AS DATE  
          FIELD PR_PROF         AS CHAR  FORMAT "X(4)"
          FIELD PR_LANG         AS CHAR  FORMAT "X(1)"
          FIELD PR_IDCARD       AS CHAR  FORMAT "X(14)"
          FIELD PR_SCOD         AS CHAR  FORMAT "X(1)"
          FIELD PR_SDATE        AS CHAR  FORMAT "x(10)"
          FIELD PR_FREEZE       AS CHAR  FORMAT "X(3)"
          FIELD PR_CRC          AS CHAR  FORMAT "X(20)".
