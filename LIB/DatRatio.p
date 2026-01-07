/* =======================================================================
      FILE: lib\DatRatio.p
   PURPOSE: Returns a Ratio between 2 Dates
            IF Day and Month are the Same then
               Ratio = Difference of Years.
    AUTHOR: N. Salloum
      Date: 31/07/2002 
            (a) Nabil Salloum
==========================================================================*/
DEF INPUT  PARAMETER Date1     AS DATE    NO-UNDO.
DEF INPUT  PARAMETER Date2     AS DATE    NO-UNDO.
DEF OUTPUT PARAMETER PD_Ratio  AS DEC     NO-UNDO.
                                      
DEF VAR LD_SmallDate    AS DATE            NO-UNDO.
DEF VAR LD_BigDate      AS DATE            NO-UNDO.
DEF VAR LD_WDate        AS DATE            NO-UNDO.
DEF VAR LI_NDays        AS INT             NO-UNDO.
DEF VAR LD_FebDate      AS DATE            NO-UNDO.

IF Date1 = Date2 THEN DO:
   PD_Ratio = 0.
   RETURN.
END.
IF Date1 > Date2 THEN
   ASSIGN LD_SmallDate = Date2
          LD_BigDate   = Date1.
ELSE
   ASSIGN LD_SmallDate = Date1
          LD_BigDate   = Date2.
IF DAY(LD_SmallDate)   = DAY(LD_BigDate) AND
   MONTH(LD_SmallDate) = MONTH(LD_BigDate) THEN DO:
   ASSIGN PD_Ratio = YEAR(LD_BigDate) - YEAR(LD_SmallDate).
END.
ELSE DO:
   /* case Inception date 29/02/yyyy : Expiry date will be 28/02/yyyy and the ratio 
      will be 0.99765 instead of 1 wich will create a discepancy with the premium  */
   ASSIGN LD_FebDate = LD_SmallDate .
   RUN lib\AddMth.p (INPUT-OUTPUT LD_FebDate, 12).
   IF DAY(LD_FebDate)   = DAY(LD_BigDate) AND
       MONTH(LD_FebDate) = MONTH(LD_BigDate) THEN DO:
       ASSIGN PD_Ratio = YEAR(LD_BigDate) - YEAR(LD_SmallDate).
   END.
   ELSE DO:
       ASSIGN LD_WDate = DATE(MONTH(LD_BigDate), DAY(LD_BigDate), YEAR(LD_BigDate) - 1) NO-ERROR.
   
    /* (a) Case of February 29 when on a Leap Year, the 29/02 of Previous Year was generating
              the "Invalid Day of Month  N.S. */
       IF ERROR-STATUS:ERROR THEN DO:
          LD_WDate = DATE(MONTH(LD_BigDate), DAY(LD_BigDate) - 1, YEAR(LD_BigDate) - 1) NO-ERROR.
       END.
       ASSIGN LI_NDays = LD_BigDate - LD_WDate.
       /* MESSAGE LI_NDays. */
       ASSIGN PD_Ratio = ((LD_BigDate - LD_SmallDate) / LI_NDays).
   END.
   
END.
RETURN.

/* eof lib\DatRatio.p */
