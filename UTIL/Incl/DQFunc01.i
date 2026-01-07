/*    File: util\incl\DQFunc01.i
  Contents: Miscellaneous Useful Functions
  
*/

/* Gets the datatype, and returns one of the following character variables:
   INTEGER,DECIMAL,DATE,LOGICAL,CHARACTER
*/

FUNCTION GetDataType RETURNS CHAR ( INPUT pcVariable AS CHAR ):

  DEF VAR iInt  AS INT  NO-UNDO.
  DEF VAR dDec  AS DEC  NO-UNDO.
  DEF VAR dDate AS DATE NO-UNDO.

  /* INTEGER() func rounds, so check it isn't a decimal value*/
  ASSIGN iInt = INTEGER(pcVariable) NO-ERROR.
  IF NOT ERROR-STATUS:ERROR AND
    iInt = DECIMAL(pcVariable) THEN RETURN "INTEGER".

  ASSIGN dDec = DECIMAL(pcVariable) NO-ERROR.
  IF NOT ERROR-STATUS:ERROR THEN RETURN "DECIMAL".

  ASSIGN dDate = DATE(pcVariable) NO-ERROR.
  IF dDate <> ? THEN RETURN "DATE".

  /* Check for log (if you want to) */
  IF LOOKUP(pcVariable, "YES,NO,TRUE,FALSE") <> 0 THEN RETURN "LOGICAL".

  /* Otherwise */
  RETURN "CHARACTER".

END FUNCTION.

FUNCTION ToLogical RETURNS LOG ( INPUT t AS CHAR ):

  RETURN (t = "YES" OR t = "TRUE").

END. /* FUNCTION ToLogical */

FUNCTION ToDate RETURNS DATE ( INPUT t AS CHAR ):

  RETURN DATE(t).

END. /* FUNCTION ToDate */

FUNCTION ToInteger RETURNS INT ( INPUT t AS CHAR ):

  RETURN INTEGER(t).

END. /* FUNCTION ToInteger */

FUNCTION ToDecimal RETURNS DEC ( INPUT t AS CHAR ):

  RETURN DECIMAL (t).

END. /* FUNCTION ToDecimal */

FUNCTION DecimalPlaces RETURNS INT ( INPUT decValue AS DEC ):
  DEF VARIABLE chrValue AS CHARACTER NO-UNDO.

  ASSIGN chrValue = STRING(decValue).
  RETURN LENGTH(chrValue) - INDEX(chrValue,".").

END FUNCTION. /* FUNCTION DecimalPlaces */

FUNCTION Date2Str RETURNS CHAR ( INPUT d AS DATE, INPUT f AS CHAR ):

  DEF VAR oldFmt AS CHAR NO-UNDO.
  DEF VAR s      AS CHAR NO-UNDO.

  ASSIGN
    f = "ymd" WHEN LOOKUP ( f, "mdy,myd,dmy,dym,ymd,ydm" ) EQ 0 
    oldFmt = SESSION:DATE-FORMAT 
    SESSION:DATE-FORMAT = f    /* ymd, dmy, mdy , see above */
    s = STRING ( d, "99999999" )
    SESSION:DATE-FORMAT = oldFmt.
  RETURN s.

END FUNCTION. /* date2Str */

FUNCTION IsNumber RETURNS LOG ( INPUT cVal AS CHAR ):
  DEF VAR liNum AS INT NO-UNDO.

  ASSIGN liNum = DECIMAL( cVal ) NO-ERROR.
  RETURN NOT ERROR-STATUS:ERROR.

END FUNCTION. /* FUNCTION IsNumber */

FUNCTION ZeroPad RETURNS CHAR ( INPUT cString AS CHAR,
                                INPUT nDigits AS INTEGER ):

  DO WHILE LENGTH(cString) < nDigits:
     ASSIGN cString = "0" + cString.
  END.
  RETURN cString.

END FUNCTION. /* FUNCTION ZeroPad */

FUNCTION IsUnknown RETURNS LOG ( INPUT cVal AS CHAR ):

  RETURN (cVal = ?).

END. /* FUNCTION IsUnknown */

FUNCTION IsAlpha RETURNS LOGICAL ( INPUT cVal AS CHAR ):

  RETURN NOT IsNumber (cVal).

END FUNCTION. /* FUNCTION IsAlpha */

FUNCTION HasAlpha RETURNS LOGICAL ( INPUT cText AS CHAR ):
  DEF VAR i AS INTEGER NO-UNDO.
  DEF VAR len AS INTEGER NO-UNDO.
  DEF VAR c AS CHARACTER NO-UNDO.

  ASSIGN len = LENGTH(cText).
  DO i = 1 TO len:
    ASSIGN c = SUBSTRING(cText, i, 1).
    IF c >= "a" AND c <= "z" THEN RETURN TRUE.
  END. /* DO i = 1 TO l */
  RETURN FALSE.

END FUNCTION. /* FUNCTION HasAlpha */

/* unEscape Notes: 
   Use the unEscape() function on email addresses or other incoming strings 
   prior to using those strings as part of any command that runs on the 
   system, such as OS-COMMAND or INPUT THROUGH.
              
   This prevents malicious users from inserting commands into their 
   information and causing your machine to execute arbitrary code. */

FUNCTION unEscape RETURNS CHAR(INPUT myText AS CHAR):

  DEF VAR badCharList AS CHAR NO-UNDO.
  DEF VAR charcount   AS INT  NO-UNDO.
    
  ASSIGN badCharList = ";,|,>,<,^,&,~n,~~,*,?,',~",[,],~{,~},~;,$".
  DO charCount = 1 to NUM-ENTRIES(badCharList):
      ASSIGN myText = REPLACE(myText,ENTRY(charCount,badCharList),"").
  END. /*charCount*/
  RETURN myText.
END FUNCTION. /* unEscape */

FUNCTION GetCWD RETURNS CHARACTER ():

  FILE-INFO:FILE-NAME = ".".
  RETURN FILE-INFO:FULL-PATHNAME.

END FUNCTION.

/* ********* Server Functions ************************************************/

FUNCTION pingHost RETURNS LOG (INPUT chrDBHost AS CHAR):

  DEF VAR pingResponse AS CHAR NO-UNDO.
  DEF VAR pingValidResponseUNIX AS CHAR NO-UNDO.
  DEF VAR pingValidResponseNT AS CHAR NO-UNDO.
  DEF VAR pingValidResponse AS CHAR NO-UNDO.
  DEF VAR pingUNIX AS CHAR NO-UNDO.
  DEF VAR pingNT AS CHAR NO-UNDO.
  DEF VAR pingCMD AS CHAR NO-UNDO.
  DEF VAR pingTimeOut AS INT NO-UNDO.
  DEF VAR hostAlive AS LOG NO-UNDO.

  ASSIGN 
      pingValidResponseUNIX = "9 bytes from"
      pingValidResponseNT = "Reply from"
      pingTimeOut = 50 /* Windows is in milliseconds, UNIX seconds */
      pingNT = "ping -l 1 -n 1 -w " + STRING(pingTimeOut) + " " + chrDBHost.
      pingUNIX = "ping -s 1 -c 1 -w " + STRING(pingTimeOut) + " " + chrDBHost.
      .

  IF "{&opsys}" = "UNIX" THEN
    ASSIGN pingCMD = pingUNIX
      pingValidResponse = pingValidResponseUNIX.
  ELSE
    ASSIGN pingCMD = pingNT
        pingValidResponse = pingValidResponseNT.

  INPUT THROUGH VALUE(pingCMD).
  pingLoop:
  REPEAT:
    IMPORT UNFORMATTED pingResponse.
    IF pingResponse BEGINS pingValidResponse THEN DO:
       ASSIGN hostAlive = TRUE.
       LEAVE pingLoop.
    END.
  END.
  INPUT CLOSE.

  RETURN hostAlive.

END FUNCTION. /* pingHost */

FUNCTION serverIsUp RETURN LOGICAL (INPUT pServer AS CHAR,
                                    INPUT pPort AS CHAR):
  DEF VAR hSocket AS HANDLE  NO-UNDO.
  DEF VAR lStatus AS LOG NO-UNDO.

  CREATE SOCKET hSocket.
  ASSIGN lStatus = hSocket:CONNECT("-H " + pServer + " -S " + pPort) NO-ERROR.
  hSocket:DISCONNECT().
  DELETE OBJECT hSocket.
  ASSIGN hSocket = ?.
  RETURN lStatus.

END FUNCTION. /* serverIsUp */

FUNCTION connectDB RETURNS LOGICAL ( INPUT chrDBName AS CHAR,
                                     INPUT chrDBHost AS CHAR,
                                     INPUT chrDBService AS CHAR ):

  IF NOT pingHost(chrDBHost) THEN RETURN FALSE.

  IF NOT serverIsUp(chrDBHost,chrDBService) THEN RETURN FALSE.

  CONNECT VALUE(chrDBName) 
          -H VALUE(chrDBHost) 
          -S VALUE(chrDBService) 
          -N TCP NO-ERROR.
  IF ERROR-STATUS:ERROR THEN RETURN FALSE.

  RETURN TRUE.

END FUNCTION. /* connectDB */


/* ********* Credit Card Validation Functions ********************************/

/*------------------------------------------------------------------ 
    File Name:     Luhn.p
    Called From:
    Programs Called:  LuhnCheck()
                      LuhnValue()
                      ValidCCNo()
    **  LuhnValue()  **
    Inputs Parameters:  LuhnOperand - value to calculate the check sum 
    Outputs Parameters: Return-Value - integer, equal to the check sum
    Program Purpose:   Calculates a Luhn Check Sum. 
    
    **  ValidLuhn()  **
    Inputs Parameters:  CheckSum - Value of the Luhn checksum
    Outputs Parameters: Return-Value - logical, true if the value is valid
    Program Purpose:   Determine if the Luhn Checksum is valid. 
               
    **  ValidCCNoCheck()  **  
    Inputs Parameters:  CCNo - credit card number, "-" and spaces allowed
    Outputs Parameters: Return-Value - logical, true if CCNo is valid
    Program Purpose:   Determine if a Credit Card Number is valid,
                       including whether is passes a Luhn check or not 
  -------------------------------------------------------------------*/

FUNCTION LuhnValue RETURNS INTEGER (INPUT LuhnOperand AS CHARACTER).
   
   DEFINE VARIABLE CheckSum AS INTEGER NO-UNDO.
   DEFINE VARIABLE Counter AS INTEGER NO-UNDO.
   DEFINE VARIABLE OddDigit AS LOGICAL NO-UNDO.
   
   IF LENGTH(LuhnOperand) = 0 THEN RETURN(?).
   ASSIGN CheckSum = 0
          OddDigit = YES.
   /* Each digit must be multiplied by either 1 or 2.  The tricky
      part is that you must alternate beginning at the right most
      digit with 1. So use a decrementing loop to start at the
      LAST digit and work from right to left. */                                
                            
   DO Counter = LENGTH(LuhnOperand) TO 1 BY -1:
      
      /* Every odd digit is multiplied by 1, even digits by two.
         Instead of doing actual multiplication by 2, just lookup
         the correct end result in a list.  This is prefered since
         any result greater than 10 must add the two digits of
         the multiplcation to achieve the final result -
         2 * 5  = 10 then 1 + 0 = 1
         2 * 6  = 12 then 1 + 2 = 3
         2 * 7  = 14 then 1 + 4 = 5, etc.   */
                                                 
      IF OddDigit THEN
         ASSIGN CheckSum = CheckSum + INTEGER(SUBSTRING(LuhnOperand,Counter,1)).
      ELSE   
         ASSIGN CheckSum = CheckSum + INTEGER(ENTRY(INTEGER(SUBSTRING(LuhnOperand,Counter,1))
                           + 1,"0,2,4,6,8,1,3,5,7,9")).
      
      ASSIGN OddDigit = NOT OddDigit.
          
   END. /* repeat */
   
   RETURN (CheckSum).
   
END. /* LuhnValue Function */

/* Valid Luhns are ones divisible by 10 */                                    
                                    
FUNCTION ValidLuhn RETURNS LOGICAL (INPUT CheckSum AS INTEGER).
   RETURN (CheckSum MOD 10 = 0).
END.

/* ValidCCNo: Validate a Credit Card Number. 
              Includes length check and validating the Luhn. */ 
         
FUNCTION ValidCCNo RETURNS LOGICAL (INPUT CCNo AS CHARACTER).
   
   /* Put Validation Logic Here */
   
   /* US CC#'s are 16 digits long, allow spaces and dashes */
   
   ASSIGN CCNo = REPLACE(CCNo," ","")
          CCNo = REPLACE(CCNo,"-","").                     
   IF LENGTH(CCNo) <>  16 THEN RETURN FALSE.
   
   /* Calculate the Luhn value, then verify it's a valid Luhn value. */
      
   RETURN ValidLuhn(LuhnValue(CCNo)).
   
END. /* ValidCCNo Function */
