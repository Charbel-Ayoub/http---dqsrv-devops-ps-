/* insur\reports\PolSerNo.i */
DEF {1} SHARED TEMP-TABLE T-POLSERNO NO-UNDO
    field PolSerNo      like POLCOM.Pol_SerNo
    field SubSerNo      like SUBFYL.Sub_SerNo
    field OrderKey      AS CHAR 
    field ToPrint       AS LOG  INIT yes
    field RenewalNotes  AS CHAR 
    index by-PolSerNo   is primary PolSerNo
    index by-OrderKey   ToPrint OrderKey.
