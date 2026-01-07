/*    File: insur\claims\UClmWord.p
   Purpose: Update Claims Record Word Index
  Elements: RC#     if Review Claim
            KT#+CatastrophyNo
            XR#     if Missing Expert Report
            LA#     if in Legal Action
            AR#     if Authority Required
            XG#     if X/Gracia Claim
            MD#     if Declaration Not Signed
            SF#     if Special Facultative Cession
            NR#     if X-Gracia AND NO R/I
            $RQ     Missing Requirement(s)
            $PRD    where PRD is the Product Code
            %Sx     Claim Status with (S) being the Claim Status
            %Bx     Source of Business (0=Direct, 1=Accepted).
            %DToken Claim Description Token with Token > 3
            %CToken Claimant Token with Token > 3
            %PPIN   CLAIMDET.PIN
            
            
*/

DEF PARAMETER BUFFER CLAIMS FOR CLAIMS.
DEF OUTPUT PARAMETER PC_Words AS CHAR  NO-UNDO.

DEF SHARED VAR GC_CoDir  AS CHAR NO-UNDO.

DEF VAR LC_Words    AS CHAR NO-UNDO.
DEF VAR LC_Work     AS CHAR NO-UNDO.
DEF VAR LC_String   AS CHAR NO-UNDO.
DEF VAR LC_Tokens   AS CHAR NO-UNDO.
DEF VAR i           AS INT  NO-UNDO.
DEF VAR LI_Tokens   AS INT  NO-UNDO.
DEF VAR CRLF        AS CHAR NO-UNDO.
DEF VAR CR          AS CHAR NO-UNDO.
DEF VAR LF          AS CHAR NO-UNDO.
DEF VAR LC_Entry    AS CHAR NO-UNDO.
DEF VAR LL_SpcFac   AS LOG  NO-UNDO.
DEF VAR LL_NoRI     AS LOG  NO-UNDO.

ASSIGN CRLF = chr(13) + chr(10)
       CR   = chr(13)
       LF   = chr(10)
       LL_NoRI   = (INDEX(CLAIMS.WordIdx, "NR#") > 0)
       LL_SpcFac = (INDEX(CLAIMS.WordIdx, "SF#") > 0)
       LC_Words = "$"   + CLAIMS.Product    + " %S" + CLAIMS.ClaimStatus +
                  " %B" + CLAIMS.Src_of_Bus.

IF NOT CLAIMS.DeclSigned THEN 
   LC_Words = LC_Words + " MD#".
IF CLAIMS.ExpertPIN > 0 AND
   NOT CLAIMS.ExpertReport THEN
   LC_Words = LC_Words + " XR#".
IF CLAIMS.LegalAction THEN
   LC_Words = LC_Words + " LA#".
IF CLAIMS.ToReview THEN
   LC_Words = LC_Words + " RC#".
IF CLAIMS.XGracia THEN
   LC_Words = LC_Words + " XG#".
ASSIGN LC_Work = ENTRY(1, CLAIMS.AuthorityData).
IF  LOOKUP(LC_Work, "Request,Granted,Refused") > 0 THEN
   LC_Words = LC_Words + " AR#".
IF CLAIMS.CatastrophyNo > 0 THEN
   LC_Words = LC_Words + " KT#" + TRIM(STRING(CLAIMS.CatastrophyNo,">>>>>>>>9")).
IF LL_SpcFac THEN
   LC_Words = LC_Words + " SF#".
IF LL_NoRI THEN
   LC_Words = LC_Words + " NR#".
  
/* Claim Description */
ASSIGN LC_String = REPLACE(CLAIMS.ClaimDesc, CRLF, " ")
       LC_String = REPLACE(LC_String, CR, " ")
       LC_String = REPLACE(LC_String, LF, " ").
CASE GC_CoDir:
     WHEN "Arope" THEN RUN CleanArope.
     OTHERWISE         RUN CleanOthers.
END.
RUN lib\AdjToken.p (LC_String, INPUT-OUTPUT LC_Tokens).
ASSIGN LI_Tokens = NUM-ENTRIES(LC_Tokens, " ").
DO i = 1 TO LI_Tokens:
   LC_Entry = "%D" + ENTRY(i, LC_Tokens, " ").
   IF LOOKUP(LC_Words, LC_Entry) = 0 THEN 
      LC_Words = LC_Words + " " + LC_Entry.
END.

/* Claimants */
ASSIGN LC_String = REPLACE(CLAIMS.Claimants, CRLF, " ")
       LC_String = REPLACE(LC_String, CR, " ")
       LC_String = REPLACE(LC_String, LF, " ").
RUN lib\AdjToken.p (LC_String, INPUT-OUTPUT LC_Tokens).
ASSIGN LI_Tokens = NUM-ENTRIES(LC_Tokens, " ").
DO i = 1 TO LI_Tokens:
   LC_Entry = "%C" + ENTRY(i, LC_Tokens, " ").
   IF LOOKUP(LC_Words, LC_Entry) = 0 THEN 
      LC_Words = LC_Words + " " + LC_Entry.
END.

FOR EACH CLAIMDET WHERE CLAIMDET.ClaimSerNo = CLAIMS.ClaimSerNo
                    AND CLAIMDET.RecType = "4" NO-LOCK:
    IF CLAIMDET.PIN > 0 THEN DO:
       LC_Entry = "P#" + TRIM(STRING(CLAIMDET.PIN,">>>>>>>9")).
       IF LOOKUP(LC_Words, LC_Entry) = 0 THEN
          LC_Words = LC_Words + " " + LC_Entry.
    END.
    ELSE DO:
       ASSIGN LC_String = CLAIMDET.ClaimantName.
       RUN lib\AdjToken.p (LC_String, INPUT-OUTPUT LC_Tokens).
       ASSIGN LI_Tokens = NUM-ENTRIES(LC_Tokens, " ").
       DO i = 1 TO LI_Tokens:
          LC_Entry = "%C" + ENTRY(i, LC_Tokens, " ").
          IF LOOKUP(LC_Words, LC_Entry) = 0 THEN 
             LC_Words = LC_Words + " " + LC_Entry.
       END.
    END.
END.
/* Check Missing Requirements */
IF CAN-FIND(FIRST CLAIMSRQ WHERE CLAIMSRQ.ClaimSerNo = CLAIMS.CLaimSerNo 
                             AND CLAIMSRQ.ReqStatus = "0" NO-LOCK) THEN DO:
   LC_Words = LC_Words + " $RQ".
END.
ASSIGN PC_Words = LC_Words.

PROCEDURE CleanArope:
   ASSIGN LC_String = REPLACE(LC_String, "CLAIM",   "")
          LC_String = REPLACE(LC_String, "OCCURED", "")
          LC_String = REPLACE(LC_String, "NATURE",  "")
          LC_String = REPLACE(LC_String, "LOSS",    "")
          LC_String = REPLACE(LC_String, "EXPERT",  "")
          LC_String = REPLACE(LC_String, ".",  " ")
          LC_String = REPLACE(LC_String, ",",  " ")
          LC_String = REPLACE(LC_String, "LB ",  "LAB ").
RETURN "".
END PROCEDURE.

PROCEDURE CleanOthers:
   ASSIGN LC_String = REPLACE(LC_String, "CLAIM",   "")
          LC_String = REPLACE(LC_String, "OCCURED", "")
          LC_String = REPLACE(LC_String, "NATURE",  "")
          LC_String = REPLACE(LC_String, "LOSS",    "")
          LC_String = REPLACE(LC_String, "EXPERT",  "").
RETURN "".
END PROCEDURE.

/* eof insur\claims\UClmWord.p */
