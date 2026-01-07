/*---------------------------------------------------------------------
         File: insur\funds\OQ-fndmr.i
        Table: fundmr
      Purpose: Other Indexes Processing used in Internal Procedure 
               "Open_Query" referenced by incl\PC-OQery.i
----------------------------------------------------------------------*/
          WHEN "2" THEN
            DO:
              OPEN QUERY CHILD-BRW 
                   FOR EACH {&CHILD-TABLE}
                       {&CHILD-WHERE} NO-LOCK
                       {&CHILD-BY-2}.
            END.
          OTHERWISE
            DO:
            END.
