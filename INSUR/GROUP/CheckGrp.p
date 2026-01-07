def var iPIN as int no-undo.
def var iNbr as int no-undo.
def var cName as char no-undo.
for each grpmbr where grpmbr.grp_serno = 70 
                  and grpmbr.rectype = "0" 
                  and grpmbr.pin > 0 no-lock:
    FIND INSURED WHERE INSURED.Product   = "_GR"
                   AND INSURED.Policy_No = grpmbr.grp_serNo
                   AND INSURED.PIN       = grpmbr.pin no-lock no-error.
    if not available insured then do:
       ASSIGN iNbr = iNbr + 1
              iPIN = grpmbr.pin.
       run lib\GetPName.p (iPIN, no, output cName).
       display grpmbr.grp_certno COLUMN-LABEL "Cert#"
               iPIN     COLUMN-LABEL "PIN"
               cName    COLUMN-LABEL "Name" FORMAT "X(30)"
          with frame xxx down stream-io.
    end.
    for each msmadep where msmadep.product = "_GR"
                       and msmadep.Policy_no = grpmbr.grp_serno
                       and msmadep.certno = grpmbr.grp_certno
                       and msmadep.rectype = grpmbr.rectype 
                       and msmadep.pin > 0 no-lock:
        FIND INSURED WHERE INSURED.Product   = "_GR"
                       AND INSURED.Policy_No = grpmbr.grp_serNo
                       AND INSURED.PIN       = msmadep.pin no-lock no-error.
        if not available insured then do:
           ASSIGN iNbr = iNbr + 1
                  iPIN = msmadep.pin.
           run lib\GetPName.p (iPIN, no, output cName).
           display grpmbr.grp_certno COLUMN-LABEL "Cert#"
                   iPIN     COLUMN-LABEL "PIN"
                   cName    COLUMN-LABEL "Name" FORMAT "X(30)"
              with frame xxx down stream-io.
        end.
    end.
end.
