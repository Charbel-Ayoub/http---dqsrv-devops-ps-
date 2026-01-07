DEF OUTPUT PARAMETER iJulian AS INT NO-UNDO.

ASSIGN iJulian = (((integer(today) - integer(date("1/1/1990"))) * 24) * 60 * 60) +
                 (integer(time)).
RETURN "".
