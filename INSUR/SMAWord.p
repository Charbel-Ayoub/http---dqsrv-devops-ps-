/*    File: insur\...\SMAWord.p
   Purpose: Update SMA Record Word Index
  Elements: C$          Class of Business
            L$          Location Code
            P$          Plot no
            Z$          Plot zone
            R$          Risk No
            A$+Token    Address Token
            T$+POLCOM.Rec_Type Policy/Proposal
            F$ID$+Token Field Token
     Notes: FAPWORD Index Structure: L#Location + Z#PlotZone + P#PlotNo + R#Risk_No + 
                                     any token > 3 Char. 
            The POLSMA.WordIndex is to be blanked when Policy is not in Force.
*/

DEF PARAMETER BUFFER POLSMA FOR POLSMA.
DEF PARAMETER BUFFER POLCOM FOR POLCOM.
DEF OUTPUT PARAMETER cResult    AS CHAR NO-UNDO.

DEF SHARED VAR GC_CoDir         AS CHAR NO-UNDO.

DEF VAR cString      AS CHAR NO-UNDO.
DEF VAR LC_Words     AS CHAR NO-UNDO.
DEF VAR LC_Work      AS CHAR NO-UNDO.
DEF VAR LC_String    AS CHAR NO-UNDO.
DEF VAR LC_Tokens    AS CHAR NO-UNDO.
DEF VAR cToken       AS CHAR NO-UNDO.
DEF VAR i            AS INT  NO-UNDO.
DEF VAR LI_Tokens    AS INT  NO-UNDO.
DEF VAR CRLF         AS CHAR NO-UNDO.
DEF VAR CR           AS CHAR NO-UNDO.
DEF VAR LF           AS CHAR NO-UNDO.
DEF VAR LC_Entry     AS CHAR NO-UNDO.

FIND FIRST PRODRI WHERE PRODRI.Product = POLCOM.Product NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PRODRI THEN RETURN "".
FIND CODES WHERE CODES.Tbl_Name = "_PRODUCT-EXTENDED"
             AND CODES.Code     = "POLSMA-WORD" NO-LOCK NO-ERROR.
  IF NOT AVAILABLE CODES THEN RETURN "".
IF LOOKUP(PRODRI.Class_Code, CODES.Eng_Full) = 0 THEN RETURN "".
ASSIGN CRLF = chr(13) + chr(10)
       CR   = chr(13)
       LF   = chr(10)
       LC_Words =  "C$" + TRIM(PRODRI.Class_Code) +
                  " L$" + TRIM(POLSMA.Loc_Code) +
                  (IF POLSMA.PlotNo <> ""
                      THEN " P$" + TRIM(REPLACE(POLSMA.PlotNo," ", ""))
                      ELSE " P$_") +
                  (IF POLSMA.PlotZone <> 0 
                      THEN " Z$" + TRIM(STRING(POLSMA.PlotZone))
                      ELSE "") +
                  " R$" + TRIM(STRING(POLSMA.Risk_No)) +
                  " T$" + POLCOM.Rec_Type.

/* Address Description */
ASSIGN LC_String = POLSMA.Building + " " + 
                   POLSMA.CityName + " " + 
                   POLSMA.StreetName.
RUN lib\AdjAddress.p(LC_String, OUTPUT cString).
IF cString <> "" THEN
   cResult = LC_Words + " " + cString.

RETURN "".

/* eof insur\SMAWord.p */
