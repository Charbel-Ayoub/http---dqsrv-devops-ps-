DEF {1} shared TEMP-TABLE T-TrmpDATA NO-UNDO
    FIELD Pol_SerNo                      AS INT  FORMAT '>>>,>>>,>>9'
    FIELD Pol_year                       AS INT  FORMAT '>>9'
    FIELD InsAge                         AS INT  FORMAT '>>9'       extent 2
    FIELD Gender                         AS CHAR FORMAT 'X(1)'      extent 2
    FIELD CntrPrd                        AS INT  FORMAT '>9'
    FIELD PayPrd                         AS INT  FORMAT '>9'
    FIELD Pay_Frq                        AS CHAR FORMAT 'X'    
    FIELD Anl_Premium                    AS DEC  FORMAT '>>>,>>>,>>>,>>9.99'
    FIELD VarRate                        AS DEC  FORMAT '>>9.99'    
    FIELD DthSubr                        AS DEC  FORMAT '>>9.99'    extent 2
    FIELD AddSubr                        AS DEC  FORMAT '>>>9.999'  extent 2
    FIELD AddSubryr                      AS INT  FORMAT '>9'        extent 2
    FIELD ptd_cvr                        AS CHAR FORMAT 'X(5)'      extent 2
    FIELD PtdSubr                        AS DEC  FORMAT '>>9.99'    extent 2
    FIELD RSRV_DTH                       AS DEC  FORMAT '>>>,>>>,>>>,>>9.99'
    FIELD RSRV_PTD                       AS DEC  FORMAT '>>>,>>>,>>>,>>9.99'
    FIELD TrmpAnlPrem                    AS DEC  FORMAT '>>>,>>>,>>>,>>9.99'
    FIELD TrmpFrqPrem                    AS DEC  FORMAT '>>>,>>>,>>>,>>9.99'
    FIELD TrmpDTHRate                    AS DEC  FORMAT '>>>9.999'  
    FIELD TrmpPTDRate                    AS DEC  FORMAT '>>>9.999'  
    FIELD TrmpDTHPrem                    AS DEC  FORMAT '>>>,>>>,>>>,>>9.99'
    FIELD TrmpPTDPrem                    AS DEC  FORMAT '>>>,>>>,>>>,>>9.99'
    FIELD TrmpDTHRSRV                    AS DEC  FORMAT '>>>,>>>,>>>,>>9.99'
    FIELD TrmpPTDRSRV                    AS DEC  FORMAT '>>>,>>>,>>>,>>9.99'
    FIELD TrmpDTHSI                      AS DEC  FORMAT '>>>,>>>,>>>,>>9.99'
    FIELD TrmpPTDSI                      AS DEC  FORMAT '>>>,>>>,>>>,>>9.99'
    INDEX T-TrmpDATA Pol_SerNo.
