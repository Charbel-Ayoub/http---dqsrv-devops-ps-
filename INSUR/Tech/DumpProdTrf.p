output to "c:\ims\prodtrf.prn" paged page-size 66.
for each prodtrf /* where PRODTRF.Product = "MDI"
                   and PRODTRF.Str_No = 3 */ no-lock:
    display PRODTRF.Product FORMAT "X(8)"
            PRODTRF.Str_No 
            PRODTRF.YValue LABEL "Y" FORMAT "X(10)"
            PRODTRF.ZValue LABEL "Z" FORMAT "X(10)"
            PRODTRF.XValue[1] LABEL "X1"
            PRODTRF.XValue[2] LABEL "X2"
            PRODTRF.XValue[3] LABEL "X3"
            PRODTRF.XValue[4] LABEL "X4"
            PRODTRF.XValue[5] LABEL "X5"
            PRODTRF.XValue[6] LABEL "X6"
            PRODTRF.XValue[7] LABEL "X7"
            PRODTRF.XValue[7] LABEL "X8"
            
      with frame xxx down stream-io width 240.
end.
output close.
