/*-------------------------------------------------------------
         File:  lib\GetStart.p
  Description:  Returns Starting Date Based on Installation
-------------------------------------------------------------*/
DEF INPUT  PARAMETER PC_CoID    AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER PD_Date    AS DATE NO-UNDO.

CASE PC_CoID:
     WHEN "Sna"   THEN PD_Date = DATE(12,01,1999).
     WHEN "Arope" THEN PD_Date = DATE(02,01,1999).
     WHEN "Adir"  THEN PD_Date = DATE(08,01,1999).
     WHEN "Nisr"  THEN PD_Date = DATE(11,01,1999).
END.
RETURN "".
/* EOF lib\GetStart.p */
