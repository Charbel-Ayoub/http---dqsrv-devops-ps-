   DEF VAR dSubFees  AS DEC NO-UNDO.
   DEF VAR LD_Drg    as dec no-undo.
   DEF VAR LD_1st    as dec no-undo.
   DEF VAR LD_COM    AS DEC NO-UNDO.
   DEF VAR LD_YPRM   AS DEC NO-UNDO.
   DEF VAR LD_YFEE   AS DEC NO-UNDO.
   DEF VAR Li_Yratio AS int NO-UNDO.
   
   IF {&SCOPD_PRM} <> 0 THEN DO:
        IF {&SCOPD_DEDUCE} THEN DO:
           IF {&SCOPD_PRM} - {&SCOPD_COST} < 0 THEN ASSIGN {&SCOPD_PRM} = {&SCOPD_COST}.
           assign {&SCOPD_FST} = {&SCOPD_PRM}
                  ld_1st    = {&SCOPD_PRM} - {&SCOPD_COST}.
        END.
        ELSE DO:
           assign {&SCOPD_FST} = {&SCOPD_PRM} + {&SCOPD_COST}
                  ld_1st    = {&SCOPD_PRM}.
        END.
        assign Li_Yratio = index("YH Q       M",{&SCOPD_FRQ})
               Li_Yratio = 1.
        assign LC_Work = (IF {&SCOPD_FRQ} = "S" THEN {&SCOPD_SFEES} ELSE {&SCOPD_RFEES})
               LD_Drg  = (IF {&SCOPD_FRQ} = "S" THEN {&SCOPD_DSFEES} ELSE {&SCOPD_DRFEES})
               LD_YPRM = (IF {&SCOPD_FRQ} = "S" THEN ld_1st ELSE (Li_Yratio * ld_1st)).
        
        RUN insur\ComputeDrgFees.p (LD_YPRM, LD_Drg, LC_Work, {&SCOPD_NDEC}, OUTPUT LD_YFEE, OUTPUT LD_COM).
        {&SCOPD_STLFEE} = (IF {&SCOPD_FRQ} = "S" THEN LD_YFEE ELSE ROUND(LD_YFEE / Li_Yratio , {&SCOPD_NDEC})).
        ASSIGN {&SCOPD_1STALL} = ld_1st - {&SCOPD_STLFEE}.
        IF {&SCOPD_FRQ} = "S" THEN DO:
           ASSIGN {&SCOPD_2ndALL} = 0 {&SCOPD_TERM} = 0 {&SCOPD_2PRM} = ? {&SCOPD_VARRATE} = 0.
        END.
        ELSE DO:
           LD_YPRM = (Li_Yratio * {&SCOPD_PRM}).
           RUN insur\ComputeDrgFees.p (LD_YPRM, LD_Drg, LC_Work, {&SCOPD_NDEC}, OUTPUT LD_YFEE, OUTPUT LD_COM).
           dSubFees = ROUND(LD_YFEE / Li_Yratio , {&SCOPD_NDEC}).
           ASSIGN {&SCOPD_2ndALL} = {&SCOPD_PRM} - dSubFees.
           IF LC_OLDFRQ = "S" THEN DO:
                IF {&SCOPD_TERM} = 0 THEN {&SCOPD_TERM} = MAX(SMAALP.PayPrd,1).
                IF {&SCOPD_2PRM} = ? THEN {&SCOPD_2PRM} = POLCOM.NEXT_PREMIUM.
                IF {&SCOPD_VARRATE}  = 0 THEN {&SCOPD_VARRATE}  = SMAALP.VarRate.
           END.
           {&SCOPD_TERM} = MAX({&SCOPD_TERM},1).
        END.
   END.
   ELSE DO:
      ASSIGN {&SCOPD_FST} = 0 {&SCOPD_STLFEE} = 0 {&SCOPD_1STALL} = 0 {&SCOPD_2ndALL} = 0.
   END.
   IF {&SCOPD_IRREG} <> 0 THEN DO:
        IF {&SCOPD_DEDUCE} THEN DO:
           IF {&SCOPD_IRREG} - {&SCOPD_ICOST} < 0 THEN ASSIGN {&SCOPD_IRREG} = {&SCOPD_ICOST}.
           assign {&SCOPD_IFST} = {&SCOPD_IRREG}
                  ld_1st    = {&SCOPD_IRREG} - {&SCOPD_ICOST}.
        END.
        ELSE DO:
           assign {&SCOPD_IFST} = {&SCOPD_IRREG} + {&SCOPD_ICOST}
                  ld_1st    = {&SCOPD_IRREG}.
        END.
        assign LC_Work = {&SCOPD_IFEES}
               LD_Drg  = {&SCOPD_DIFEES}.
        RUN insur\ComputeDrgFees.p (ld_1st, LD_Drg, LC_Work, {&SCOPD_NDEC}, OUTPUT {&SCOPD_ISTLFEE}, OUTPUT LD_COM).
        ASSIGN {&SCOPD_I1stALL} = ld_1st - {&SCOPD_ISTLFEE}.
   END.
   ELSE DO:
        ASSIGN {&SCOPD_IFST} = 0 {&SCOPD_ISTLFEE} = 0 {&SCOPD_I1stALL} = 0.
   END.
