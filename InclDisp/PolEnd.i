POLCOM.Product + "/" + TRIM(STRING(POLCOM.Policy_no,">>>>>>>9")) +
(IF POLCOM.Endors_No > 0 THEN ("-" + TRIM(STRING(POLCOM.Endors_No,">>>>>>>9"))) ELSE "")
        LABEL "Policy/End#" FORMAT "X(17)"
