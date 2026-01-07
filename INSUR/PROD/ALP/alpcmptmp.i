DEF {1} shared TEMP-TABLE T-CMPDATA NO-UNDO
    FIELD Pol_SerNo                      AS INT  FORMAT '>>>,>>>,>>9'
    FIELD Product                        AS CHAR FORMAT 'X(3)'
    FIELD Str_No                         AS INT  FORMAT '>>>9'
    FIELD Cur_Code                       AS CHAR FORMAT '99'
    FIELD Income                         AS DEC  FORMAT "9,999,999,999.99"
    FIELD PrmPct                         AS DEC  FORMAT "999.99"
    FIELD Cmp_opt                        AS CHAR FORMAT 'X'
    FIELD Pay_Frq                        AS CHAR FORMAT 'X'    
    FIELD Pay_Mode                       AS CHAR FORMAT 'X'    
    FIELD Frst_Premium                   AS DEC  FORMAT '>>>,>>>,>>>,>>9.99'    
    FIELD Frq_Premium                    AS DEC  FORMAT '>>>,>>>,>>>,>>9.99'
    FIELD Anl_Premium                    AS DEC  FORMAT '>>>,>>>,>>>,>>9.99'
    FIELD VarRate                        AS DEC  FORMAT '>>9.99'    
    FIELD CvrA_amt                       AS DEC  FORMAT '>,>>>,>>>,>>9.99'
    FIELD CvrA_Decreasing_amt            AS DEC  FORMAT '>,>>>,>>>,>>9.99'
    FIELD CvrA_var                       AS DEC  FORMAT '>>9.99'
    FIELD CvrB_amt                       AS DEC  FORMAT '>,>>>,>>>,>>9.99'
    FIELD CvrB_var                       AS DEC  FORMAT '>>9.99'
    FIELD CvrB_mth                       AS INT  FORMAT '>>9'
    FIELD CvrC_amt                       AS DEC  FORMAT '>,>>>,>>>,>>9.99'
    FIELD CvrC_PCT                       AS int  FORMAT '>>9'
    FIELD CvrC_var                       AS DEC  FORMAT '>>9.99'
    FIELD CvrE_amt                       AS DEC  FORMAT '>,>>>,>>>,>>9.99'
    FIELD CvrE_var                       AS DEC  FORMAT '>>9.99'
    FIELD SoPortFolio                    AS DEC  FORMAT '>,>>>,>>>,>>9.99'
    FIELD PTD_Pct_DTH                    AS DEC  FORMAT '>>9.99'
    FIELD Acc_amt                        AS DEC  FORMAT '>,>>>,>>>,>>9.99'
    FIELD Acc_var                        AS DEC  FORMAT '>>9.99'
    FIELD War_amt                        AS DEC  FORMAT '>,>>>,>>>,>>9.99'
    FIELD War_var                        AS DEC  FORMAT '>>9.99'
    FIELD War_max                        AS DEC  FORMAT '>,>>>,>>>,>>9.99'
    FIELD AcqRates                       AS CHAR FORMAT 'X(40)'
    FIELD AcqEntry                       AS INT  FORMAT '>9'
    FIELD Pol_year                       AS INT  FORMAT '>>9'
    FIELD Bst_amt                        AS DEC  FORMAT '>,>>>,>>>,>>9.99'
    FIELD Bst_var                        AS DEC  FORMAT '>>9.99'
    FIELD Bst_Startyr                    AS INT  FORMAT '>9'
    FIELD Bst_Eachyr                     AS INT  FORMAT '>9'
    FIELD Bst_nbr                        AS INT  FORMAT '>9'
    FIELD Bst_frqyrly                    AS LOG  
    FIELD Retir_opt                      AS CHAR FORMAT 'X(1)'
    FIELD Annuity_year                   AS INT  FORMAT '>9'
    FIELD Sop_Inv                        AS DEC  FORMAT '>,>>>,>>>,>>9.99'
    FIELD ManagFees                      AS DEC  FORMAT '>,>>>,>>>,>>9.99'
    FIELD AgeCompMthod                   AS CHAR FORMAT 'X(1)'
    FIELD PayPrd                         AS INT  FORMAT '>9'
    FIELD CntrPrd                        AS INT  FORMAT '>9'
    FIELD InsPin                         AS INT  FORMAT '>>>>>>>>9' extent 2
    FIELD InsAge                         AS INT  FORMAT '>>9'       extent 2
    FIELD Gender                         AS CHAR FORMAT 'X(1)'      extent 2
    FIELD trmAge                         AS INT  FORMAT '>>9'       extent 2
    FIELD dth_cvr                        AS CHAR FORMAT 'X(5)'      extent 2
    FIELD DthSubr                        AS DEC  FORMAT '>>9.99'    extent 2
    FIELD AddSubr                        AS DEC  FORMAT '>>>9.999'  extent 2
    FIELD AddSubryr                      AS INT  FORMAT '>9'        extent 2
    FIELD ptd_cvr                        AS CHAR FORMAT 'X(5)'      extent 2
    FIELD PtdSubr                        AS DEC  FORMAT '>>9.99'    extent 2
    FIELD Acc_cvr                        AS CHAR FORMAT 'X(5)'      extent 2
    FIELD AccRate                        AS DEC  FORMAT '>>9.99'    extent 2
    FIELD AccSubr                        AS DEC  FORMAT '>>9.99'    extent 2
    FIELD War_cvr                        AS CHAR FORMAT 'X(5)'      extent 2
    FIELD WarRate                        AS DEC  FORMAT '>>9.99'    extent 2
    FIELD WarSubr                        AS DEC  FORMAT '>>9.99'    extent 2
    FIELD CvrA_Decreasing                AS LOG  
    FIELD SAR_Type                       AS CHAR FORMAT 'X(1)'
    FIELD prem_no                        AS INT  FORMAT ">9" 
    FIELD FRQ_Sop                        AS DEC  FORMAT '>,>>>,>>>,>>9.99' extent 11
    FIELD min_rate_dth                   AS DEC  FORMAT ">>9.9999999"
    FIELD min_rate_PTD                   AS DEC  FORMAT ">>9.9999999"
    FIELD RSRV_DTH                       AS DEC  FORMAT '>>>,>>>,>>>,>>9.99'
    FIELD RSRV_PTD                       AS DEC  FORMAT '>>>,>>>,>>>,>>9.99'
    FIELD RSRV_ACC                       AS DEC  FORMAT '>>>,>>>,>>>,>>9.99'
    FIELD RSRV_WAR                       AS DEC  FORMAT '>>>,>>>,>>>,>>9.99'
    FIELD Acc_PCT                        AS DEC  FORMAT '999.99' extent 2
    FIELD WAR_PCT                        AS DEC  FORMAT '999.99' extent 2
    FIELD CMP_FRQINT                     AS LOG  
    INDEX T-CMPDATA Pol_SerNo.

DEF {1} shared TEMP-TABLE T-CMPDPND NO-UNDO
    FIELD Pol_SerNo                      AS INT  FORMAT '>>>,>>>,>>9'
    FIELD Dp_seq                         AS INT  FORMAT '>9'
    FIELD Dp_age                         AS INT  FORMAT '>>9'
    FIELD Dp_Schl_Term_Age               AS INT  FORMAT '>9'
    FIELD Dp_CvrC_pct                    AS INT  FORMAT ">>9"
    FIELD Dp_Schooling                   AS DEC  FORMAT '>,>>>,>>>,>>9.99'
    FIELD Dp_unv_yr                      AS INT  FORMAT '>9'
    FIELD Dp_university                  AS DEC  FORMAT '>,>>>,>>>,>>9.99'
    FIELD Dp_unv_st_age                  AS INT  FORMAT '>>9'
    FIELD Dp_unv_var                     AS DEC  FORMAT '>>9.99'
INDEX T-CMPDPND Pol_SerNo Dp_seq.


    
