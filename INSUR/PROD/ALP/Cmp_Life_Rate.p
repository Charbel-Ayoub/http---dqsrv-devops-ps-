/*
    Procedure Cmp_Life_Rate:
*/
    {INCL\SYSVAR.I}
    DEFINE INPUT  parameter PannRateTbl as CHAR no-undo.
    DEFINE INPUT  parameter Pann_age1   as INT  no-undo.
    DEFINE INPUT  parameter Pgender1    as CHAR no-undo.
    DEFINE INPUT  parameter Pann_age2   as INT  no-undo.
    DEFINE INPUT  parameter Pgender2    as CHAR no-undo.
    DEFINE INPUT  parameter Pvar        as DEC  no-undo.
    DEFINE INPUT  parameter Prate       as DEC  no-undo.
    DEFINE INPUT  parameter Pgr_yrs     as INT  no-undo.
    DEFINE INPUT  parameter Pd_annfee   as DEC  no-undo.
    DEFINE INPUT  parameter Pi_nyrs     as INT  no-undo.
    DEFINE OUTPUT parameter Pret        as dec  no-undo.

    DEFINE VAR              li          AS INT NO-UNDO.
    DEFINE VAR              lj          AS INT NO-UNDO.
    DEFINE VAR              lj1         AS INT NO-UNDO.
    DEFINE VAR              lj2         AS INT NO-UNDO.
    DEFINE VAR              li_age      AS INT NO-UNDO.
    DEFINE VAR              li_age0     AS INT NO-UNDO.
    DEFINE VAR              Ld_rate     AS DEC NO-UNDO.
    DEFINE VAR              Ld_rate2    AS DEC NO-UNDO.
    DEFINE VAR              ld_ratiogr  AS DEC NO-UNDO. /* SNA = 120 MEDGULF = 99*/
    DEFINE VAR              ld_rate0    AS DEC NO-UNDO.
    DEFINE VAR              Lannuitytblcode AS CHAR NO-UNDO.
    DEFINE VAR              Ld1_rate    AS DEC NO-UNDO.
    DEFINE VAR              Ld2_rate    AS DEC NO-UNDO.
    DEFINE VAR              Lpr         AS DEC NO-UNDO.
    DEFINE VAR              Lpr1        AS DEC NO-UNDO.
    DEFINE VAR              Lpr2        AS DEC NO-UNDO.
    DEFINE VAR              Lpret       AS DEC NO-UNDO.
    DEFINE VAR              Lpret1      AS DEC NO-UNDO.
    DEFINE VAR              Lpret2      AS DEC NO-UNDO.
    DEFINE VAR              Ltb1        AS DEC EXTENT 120 NO-UNDO.
    DEFINE VAR              Ltb2        AS DEC EXTENT 120 NO-UNDO.
    
    ASSIGN ld_rate0 = prate
           Lannuitytblcode = (IF GC_CODIR = "MEDGULF" THEN "5" ELSE "A")
           Pi_nyrs  = (IF Pi_nyrs = 0 THEN 120 ELSE Pi_nyrs).

    ASSIGN Lpret    = 0
           Lpret1   = 0
           Lpret2   = 0
           Lpr      = 1
           Lpr1     = 1
           Lpr2     = 1
           Pvar     = (1 + (Pvar  / 100))
           Prate    = (1 + (Prate / 100))
           li_age0  = Pi_nyrs - max(Pann_age1,Pann_age2)
           li_age   = min(Pann_age1,Pann_age2) 
           li_age   = (IF li_age = 0 THEN  Pann_age1 ELSE li_age).
    DO  li = Pann_age1 TO Pi_nyrs:
        run insur\PROD\ALP\getqxrat1.p(Lannuitytblcode,PannRateTbl,Li,Pgender1,1,OUTPUT Ld_rate).
        if return-value <> "" OR Ld_rate = 0 then ASSIGN Ld_rate = 1000.
        ASSIGN Lj       = Li - Pann_age1 + 1
               Ltb1[Lj] = ld_rate.
        IF Li >= (Pann_age1 + Pgr_yrs) THEN DO:
           ASSIGN Lpret1 = Lpret1 + (Lpr1 * EXP((Pvar / Prate),(Li - Pann_age1))).
        END.
        ASSIGN Lpr1 = Lpr1 * (1 - (Ld_rate / 1000)).
        
    END.
    
    IF  Pann_age2 > 0 THEN DO:
        DO  li = Pann_age2 TO Pi_nyrs:
            run insur\PROD\ALP\getqxrat1.p(Lannuitytblcode,PannRateTbl,Li,Pgender2,1,OUTPUT Ld_rate).
            if return-value <> "" OR Ld_rate = 0 then ASSIGN Ld_rate = 1000.
            ASSIGN Lj       = Li - Pann_age2 + 1
                   Ltb2[Lj] = ld_rate.
            IF Li >= (Pann_age2 + Pgr_yrs) THEN DO:
               ASSIGN Lpret2 = Lpret2 + (Lpr2 * EXP((Pvar / Prate),(Li - Pann_age2))).
            END.
            ASSIGN Lpr2 = Lpr2 * (1 - (Ld_rate / 1000)).
        END.

        DO  Li = 1 TO Li_age0:
            ASSIGN Ld_rate = Ltb1[Li] + Ltb2[Li] - (Ltb1[Li] * Ltb2[Li] / 1000).
            IF Li >= Pgr_yrs THEN DO:
               ASSIGN Lpret = Lpret + (Lpr * EXP((Pvar / Prate),(Li - 1))).
            END.
            ASSIGN Lpr  = Lpr  * (1 - (Ld_rate / 1000)).
        END.
    END.
    ASSIGN Pret = Lpret1.
    IF Pgr_yrs > 0 THEN DO:
       run INSUR\PROD\ALP\Cmp_Ann_Rate.P(0,ld_rate0,Pgr_yrs,0,output ld_ratiogr).
       if return-value <> "" then return "Error in Annuity Computation 1".
       ASSIGN Pret = Lpret1 + ( 1 / ld_ratiogr).
    END.
    IF Pann_age2 > 0 THEN ASSIGN Pret = Lpret1 + Lpret2 - Lpret.
    ASSIGN Pret = ROUND((1 / Pret * (1 - (Pd_annfee / 100))),6).
RETURN "".
