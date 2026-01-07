          WHEN "2" THEN
            DO:
              OPEN QUERY MAIN-BRW 
                   FOR EACH {&MAIN-TABLE} 
                       {&MAIN-WHERE} NO-LOCK
                       {&MAIN-By-2}.
            END.
