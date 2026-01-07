/*    File: lib\Fraction.p
   Purpose: Compute CommonFraction from a Decimal Value */

DEF INPUT  PARAMETER Dec-Val  AS DEC  NO-UNDO.
DEF OUTPUT PARAMETER Fraction AS CHAR NO-UNDO.

DEF VAR denominator AS INT  FORMAT ">>>9"  NO-UNDO.
DEF VAR numerator   AS INT  FORMAT ">>>9"  NO-UNDO.
DEF VAR gcd-value   AS INT  FORMAT ">>>9"  NO-UNDO.
DEF VAR a           AS INT                 NO-UNDO.
DEF VAR tmp-str     AS CHAR FORMAT "x(32)" NO-UNDO.
 
FUNCTION GCD RETURNS INTEGER (INPUT x AS INT, INPUT y AS INT):    
DEF VAR temp AS INT NO-UNDO.    
    DO WHILE (y > 0):
        ASSIGN temp = x
               x    = y
               y    = temp modulo x.
    END.
    RETURN x.    
END FUNCTION.
 
  ASSIGN numerator   = 0
         denominator = 0
         gcd-value   = 0
         fraction    = "".
 
  ASSIGN a           =  r-index(string(dec-val), ".")
         tmp-str     =  substring(string(dec-val),a + 1)        
         fraction    =  substring(string(dec-val), 1, a - 1)       
         numerator   =  integer(tmp-str)
         a           =  length(tmp-str)        
         denominator =  exp(10,a)
         gcd-value   =  GCD(numerator,denominator)        
         numerator   =  numerator / gcd-value
         denominator =  denominator / gcd-value.
  IF fraction = "" THEN
     fraction = string(numerator) + "/" + string(denominator).
  ELSE
     fraction = fraction + " " + string(numerator) + "/" + 
                 string(denominator).

RETURN "". 
