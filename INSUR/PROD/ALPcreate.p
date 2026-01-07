   /*{TheCompanyName.i}*/
   DEF stream t-stream.
   DEF stream f-stream.
   DEF stream l-stream.
   DEF BUFFER B-ALPARAMS FOR ALPARAMS.
   DEF VAR LC_STRING AS CHAR FORMAT "X(100)" NO-UNDO.
   DEF VAR LC_WORK   AS CHAR NO-UNDO.
   def var li_count  as INT  INIT 1 NO-UNDO.
   def var LL_count  as LOG  INIT FALSE NO-UNDO.
   output stream t-stream to insur\prod\{&TheCompanyName}\alpstr.i.
   output stream f-stream to insur\prod\{&TheCompanyName}\alpfield.i.
   output stream l-stream to insur\prod\{&TheCompanyName}\alplist.i.
   FORM WITH FRAME hdr-OUT DOWN WIDTH 100 NO-LABELS NO-BOX USE-TEXT STREAM-IO.
   FORM WITH FRAME hdr-OUTX DOWN WIDTH 100 NO-LABELS NO-BOX USE-TEXT STREAM-IO.
   FORM WITH FRAME hdr-OUTY DOWN WIDTH 100 NO-LABELS NO-BOX USE-TEXT STREAM-IO.
   FORM WITH FRAME det-OUT DOWN WIDTH 100 NO-LABELS NO-BOX USE-TEXT STREAM-IO.
   FORM WITH FRAME FTR-OUT DOWN WIDTH 100 NO-LABELS NO-BOX USE-TEXT STREAM-IO.
   ASSIGN LC_STRING = "DEF " + CHR(123) + "1" + CHR(125) + " " + CHR(123) + "2" + CHR(125) + " TEMP-TABLE T-STRALP1 NO-UNDO".
   DISPLAY stream t-stream LC_STRING with frame hdr-OUT.
   /***************/
   LC_WORK = "Product".
   ASSIGN LC_STRING = "FIELD " + LC_WORK + FILL(" ",30 - LENGTH(LC_WORK))
                               + " AS char FORMAT 'X(3)'".
   DISPLAY stream t-stream LC_STRING with frame det-OUT.
   DOWN STREAM T-STREAM WITH FRAME DET-OUT.
   /***************/
   LC_WORK = "Str_No".
   ASSIGN LC_STRING = "FIELD " + LC_WORK + FILL(" ",30 - LENGTH(LC_WORK))
                               + " AS INT  FORMAT '>>>9'".
   DISPLAY stream t-stream LC_STRING with frame det-OUT.
   DOWN STREAM T-STREAM WITH FRAME DET-OUT.
   /***************/
   LC_WORK = "ALP_KEY".
   ASSIGN LC_STRING = "FIELD " + LC_WORK + FILL(" ",30 - LENGTH(LC_WORK))
                               + " AS CHAR  FORMAT 'X(10)'".
   DISPLAY stream t-stream LC_STRING with frame det-OUT.
   DOWN STREAM T-STREAM WITH FRAME DET-OUT.
   /***************/   
   FOR EACH B-ALPARAMS NO-LOCK:
       IF INDEX("HEP",B-ALPARAMS.Category) > 0 THEN NEXT.
       CASE b-ALPARAMS.VarType:
            WHEN "Chr" THEN LC_WORK = "CHAR".
            WHEN "Int" THEN LC_WORK = "INT ".
            WHEN "Dec" THEN LC_WORK = "DEC ".
            WHEN "Dat" THEN LC_WORK = "DATE".
            WHEN "Log" THEN LC_WORK = "LOG ".
       END.
       ASSIGN LC_STRING = "FIELD " + B-ALPARAMS.VarID + FILL(" ",30 - LENGTH(B-ALPARAMS.VarID))
                                   + " AS " + LC_WORK.
       
       IF B-ALPARAMS.VarFormat <> "" THEN 
          ASSIGN LC_STRING = LC_STRING + " FORMAT '" + B-ALPARAMS.VarFormat + "'".
       
       DISPLAY stream t-stream LC_STRING with frame det-OUT.
       DOWN STREAM T-STREAM WITH FRAME DET-OUT.
       LI_COUNT = LI_COUNT + 1.
       IF LI_COUNT > 134 THEN DO:
          ASSIGN LC_STRING = "      .".
          DISPLAY stream t-stream LC_STRING with frame hdr-OUTX.
          ASSIGN LC_STRING = "DEF " + CHR(123) + "1" + CHR(125) + " " + CHR(123) + "2" + CHR(125) + " TEMP-TABLE T-STRALP NO-UNDO LIKE T-STRALP1".
          DISPLAY stream t-stream LC_STRING with frame hdr-OUT.
          LI_COUNT = 1.
          LL_count = TRUE.
       END.
       /***********/
       IF INDEX("T",B-ALPARAMS.Category) > 0 THEN do:
            ASSIGN LC_STRING = "WHEN '" + B-ALPARAMS.VarID + "'" + FILL(" ",30 - LENGTH(B-ALPARAMS.VarID)) +
                               " THEN LC_RELVAL = T-STRALP." + B-ALPARAMS.VarID + ".".
            DISPLAY stream l-stream LC_STRING with frame det-OUT.
            DOWN STREAM l-STREAM WITH FRAME DET-OUT.
       
       end.
       else do:
            CASE b-ALPARAMS.VarType:
                 WHEN "Chr" THEN LC_WORK = " = lc_value.".
                 WHEN "Int" THEN LC_WORK = " = li_value.".
                 WHEN "Dec" THEN LC_WORK = " = ld_value.".
                 WHEN "Dat" THEN LC_WORK = " = ld_date. ".
                 WHEN "Log" THEN LC_WORK = " = ll_value.".
            END.
            ASSIGN LC_STRING = "WHEN '" + B-ALPARAMS.VarID + "'" + FILL(" ",30 - LENGTH(B-ALPARAMS.VarID)) +
                               " THEN T-STRALP." + B-ALPARAMS.VarID + LC_WORK.
            DISPLAY stream f-stream LC_STRING with frame det-OUT.
            DOWN STREAM f-STREAM WITH FRAME DET-OUT.
       end.
   END.
   /***************/
    IF LL_count = FALSE THEN DO:
       ASSIGN LC_STRING = "      .".
       DISPLAY stream t-stream LC_STRING  with frame hdr-OUTY.
       ASSIGN LC_STRING = "DEF " + CHR(123) + "1" + CHR(125) + " " + CHR(123) + "2" + CHR(125) + " TEMP-TABLE T-STRALP NO-UNDO LIKE T-STRALP1".
       DISPLAY stream t-stream LC_STRING with frame hdr-OUT.
    END.
   ASSIGN LC_STRING = "INDEX T-STRALP Product Str_No ALP_KEY.".
   DISPLAY stream t-stream LC_STRING with frame FTR-OUT.
   output stream t-stream close.
   output stream f-stream close.
   output stream l-stream close.
return "".
