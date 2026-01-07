/* insur\PaySchedule */
   LC_Work = "".
   /* ENABLED ******************* */
   IF POLCOM.PaymentSchedule <> "" THEN DO:

      DEFINE NEW SHARED TEMP-TABLE T-UNPAID NO-UNDO LIKE UNPAID.
      DEFINE NEW SHARED TEMP-TABLE T-UNPDET NO-UNDO LIKE UNPDET
             FIELD NDays AS INT LABEL "#Days" FORMAT ">>>,>>9"
             FIELD Ratio AS DEC DECIMALS 9 LABEL "Ratio" FORMAT ">,>>9.999999999"
             FIELD DueDate LIKE UNPAID.DueDate.
      RUN acc\SchPayment.p (BUFFER UNPAID, POLCOM.PaymentSchedule).
      LC_Work = RETURN-VALUE.
      RUN acc\RSPGen.p (UNPAID.ReferCode, UNPAID.SerialNo, "RSP#").
      LC_Work = RETURN-VALUE.
   END.
   /*************************************** */
