/*  Cmp_Ann_rate 
    Parameters: Pd_var      variation rate
                Pd_rat      Technical/Proj1/Proj2 rate
                Pd_ann_yr   Number of annuity year
                Pd_annfee   Fees on annuity
                Pd_ratio    return Ratio to apply
                
*/
    define input  parameter Pd_var    as dec no-undo.
    define input  parameter Pd_rat    as dec no-undo.    
    define input  parameter Pd_ann_yr as int no-undo.    
    define input  parameter Pd_annfee as dec no-undo.
    define output parameter Pd_ratio  as dec no-undo.    
    
    define var Ld_ratio  as dec no-undo.
    define var Ld_var    as dec no-undo.
    define var Ld_rat    as dec no-undo.

    if Pd_ann_yr = 1 then Pd_annfee = 0.

    assign ld_var = Pd_var    
           ld_var = (1 + (Ld_var / 100))
           ld_rat = (1 + (Pd_rat / 100)).
    
    if ld_var = ld_rat then ld_ratio = Pd_ann_yr.
                       else Ld_ratio = (1 - exp((Ld_var / Ld_rat),Pd_ann_yr)) / (1 - (Ld_var / Ld_rat)).
                       
    assign Ld_ratio = round((1 / Ld_ratio * (1 - (Pd_annfee / 100))),6)
           Pd_ratio = Ld_ratio.
    
    Return "".

