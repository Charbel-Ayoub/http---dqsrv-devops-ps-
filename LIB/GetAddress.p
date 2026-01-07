DEF INPUT  PARAM PI_PIN     AS INT  NO-UNDO.
DEF INPUT  PARAM LI_ADRSEQ  AS INT  NO-UNDO.
DEF OUTPUT PARAM LC_Address AS CHAR NO-UNDO. 
DEF OUTPUT PARAM LC_PHONE   AS CHAR NO-UNDO. 
DEF OUTPUT PARAM LC_OTHER   AS CHAR NO-UNDO. 
DEF OUTPUT PARAM LC_TYPE    AS CHAR NO-UNDO.

ASSIGN LC_ADDRESS = ""
       LC_PHONE   = ""
       LC_OTHER   = ""
       LC_TYPE    = "".

FIND PERSONS WHERE PERSONS.PIN = PI_PIN NO-LOCK NO-ERROR.
FIND ADDRESS WHERE ADDRESS.PIN = PI_PIN 
               AND ADDRESS.Adr_Seq = li_adrseq NO-LOCK NO-ERROR.
IF AVAILABLE ADDRESS THEN DO:
   ASSIGN LC_TYPE    = (IF ADDRESS.Adr_type <> "R" THEN "Business" ELSE "Residence")
          LC_Address = (IF ADDRESS.Adr_type <> "R"
                         THEN (ADDRESS.CoName + "-")
                         ELSE "") +
                         ADDRESS.Adr_Line1 + 
                     (IF ADDRESS.Adr_Line2 <> ""
                         THEN (" - " + ADDRESS.Adr_Line2)
                         ELSE "") +
                     (IF ADDRESS.Adr_Line3 <> "" 
                         THEN (" - " + ADDRESS.Adr_Line3)
                         ELSE "") 
         LC_PHONE   = ADDRESS.Adr_Phone[1] + " " + ADDRESS.Adr_Phone[2] + " " + ADDRESS.Adr_Phone[3]
         LC_PHONE   = (IF TRIM(LC_PHONE) <> ""
                          THEN (" Phone# " + LC_PHONE)
                          ELSE "") +
                     (IF ADDRESS.Adr_Pobox <> ""
                         THEN (" - POB: " + ADDRESS.Adr_Pobox)
                         ELSE "").
END.
IF AVAIL PERSONS THEN
   ASSIGN LC_other = (if PERSONS.Mobile <> "" then (" Mobile: " + PERSONS.Mobile) else "") 
          LC_other = LC_other + (if PERSONS.Email  <> "" then (" E-mail: " + PERSONS.Email) else "").
