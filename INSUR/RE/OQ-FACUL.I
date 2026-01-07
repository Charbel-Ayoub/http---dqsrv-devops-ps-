/*---------------------------------------------------------------------
         File: insur\re\OQ-Facul.i
        Table: FACULT
         Date: July 12, 1996.
      Purpose: Other Indexes Processing used in Internal Procedure 
               "Open_Query" referenced by incl\PC-OQery.i
----------------------------------------------------------------------*/
          WHEN "2" THEN
            DO:
              OPEN QUERY MAIN-BRW 
                   FOR EACH {&MAIN-TABLE}
                       {&MAIN-WHERE} NO-LOCK
                       {&MAIN-BY-2}.
            END.
          OTHERWISE
            DO:
            END.
