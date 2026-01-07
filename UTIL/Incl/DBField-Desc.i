 (IF AVAILABLE _Field 
     THEN 
     (
        "- Label: " + (IF _Field._Label <> ? AND 
                        _Field._Label <> "" THEN _Field._Label ELSE "(Not Defined)") + 
                  "   - Format: " + _Field._Format + CHR(10) +
        "- Type: " + _Field._Data-Type +
           (IF _Field._Decimals <> ? AND
               _Field._Decimals > 0 
               THEN "    - Decimals: " + TRIM(STRING(_Field._Decimals)) ELSE "") +
           (IF _Field._Extent <> ? AND
               _Field._Extent > 0 
               THEN ("   - Extent: " + TRIM(STRING(_Field._Extent))) ELSE "") + CHR(10) +
        "- Help: " + (IF _Field._Help <> ? AND 
                         _Field._Help <> "" THEN _Field._Help ELSE "(Not Defined)") + CHR(10) +
        "- Desc: " + (IF _Field._Desc <> ? AND
                         _Field._Desc <> "" THEN _Field._Desc ELSE "(Not Defined)") + CHR(10) +
        "- View-As: " + (IF _Field._View-As <> ? THEN _Field._View-As ELSE "") + CHR(10) +
        ""
      )
     ELSE "(_Field Record Not AVAILABLE)")
