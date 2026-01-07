/*---------------------------------------------------------------------
         File: \dqprog\util\OQ-Users.i
        Table: USERS
         Date: October 19, 1995.
      Purpose: Other Indexes Processing used in Internal Procedure 
               "Open_Query" referenced by incl\TM-OQery.i
----------------------------------------------------------------------*/
          WHEN "2" THEN
            DO:
              OPEN QUERY MAIN-BRW 
                   FOR EACH {&MAIN-TABLE}
                       {&MAIN-WHERE} NO-LOCK
                       {&MAIN-BY-2}.
            END.
          WHEN "3" THEN
            DO:
              OPEN QUERY MAIN-BRW 
                   FOR EACH {&MAIN-TABLE}
                       {&MAIN-WHERE} NO-LOCK
                       {&MAIN-BY-3}.
            END.
          OTHERWISE
            DO:
            END.
