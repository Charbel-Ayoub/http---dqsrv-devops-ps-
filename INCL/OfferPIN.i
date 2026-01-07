/* File: incl\OfferPin.i -  Get Offer PIN */
DEF VAR LI_OfferPIN     AS INT  NO-UNDO.
DEF VAR LL_Offer        AS LOG  NO-UNDO.
RUN lib\GetParam.p ("_SYSTEM.INI", "_OFFER-NO-PIN", OUTPUT LC_Work).
 IF RETURN-VALUE = "ERROR" THEN LC_Work = "0".
ASSIGN LI_OfferPIN = INTEGER(LC_Work).
