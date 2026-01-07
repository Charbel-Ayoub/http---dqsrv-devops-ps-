/*      File: incl\DBCount.i 
  Parameters: DB-TABLE
              WHERE-CLAUSE
              &COUNTER
*/
FOR EACH {&DB-TABLE} FIELDS {&WHERE-CLAUSE} NO-LOCK {&COUNTER} = 1 TO {&COUNTER} + 1:
END.
