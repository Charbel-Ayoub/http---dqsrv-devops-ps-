/* 
   Compute Cover E amount 
    
   Parameters: Ppol_serno is the contract pol_serno
               PVarrate is the Variation Rate
               Ptchrate is the technichal rate
               Priod    is the contract payment period
               Ptrg_amt is the University target amount per year if exist (input-output)
               PcvrEamt return the amount od Cover E.
*/

define input        parameter Ppol_serno    as int no-undo.
define input        parameter Pvarrate      as dec no-undo.
define input        parameter Ptchrate      as dec no-undo.
define input        parameter Priod         as int no-undo. 
define OUTPUT       parameter Ptrg_amt      as dec no-undo.
define output       parameter PcvrEamt      as dec no-undo.

DEF BUFFER T-ALPDPND   FOR ALPDPND.

define var Ld_rat   as dec no-undo.
define var Ld_1var  as dec no-undo.
define var Ld_1tch  as dec no-undo.
define var Ld_amt   as dec no-undo.
define var Ld_tamt  as dec no-undo.

Assign Ld_1var = (1 + (Pvarrate / 100))
       Ld_1tch = (1 + (Ptchrate / 100))
       Ld_rat  = Ld_1var / Ld_1tch
       Ld_tamt = 0.
FOR EACH t-alpdpnd WHERE t-alpdpnd.pol_serno = Ppol_serno NO-LOCK:
    Ld_amt = t-ALPDPND.Dp_university * EXP(Ld_1var,(t-ALPDPND.Dp_unv_st_Age - t-ALPDPND.Dp_Age)).

    IF Ld_rat = 1 THEN ASSIGN Ld_amt = Ld_amt * t-ALPDPND.Dp_unv_yr.
    ELSE ASSIGN ld_amt = ld_amt * (1 - EXP(ld_rat,t-ALPDPND.Dp_unv_yr)) / (1 - ld_rat).

    ASSIGN ld_tamt = ld_tamt + (ld_amt * EXP(Ld_1tch,(Priod - t-ALPDPND.Dp_unv_st_Age + t-ALPDPND.Dp_Age))).
END.
ASSIGN Ptrg_amt = ROUND(ld_tamt + 0.40 , 0)
       PcvrEamt = ROUND((ld_tamt / EXP(Ld_1tch,(Priod - 0.5))) + 0.4,0).
Return "".

