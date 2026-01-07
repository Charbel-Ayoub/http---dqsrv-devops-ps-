/*---------------------------------------------------------------------
         File: root\OQ-Codes.i
        Table: CODES
         Date: October 11, 1995.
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
