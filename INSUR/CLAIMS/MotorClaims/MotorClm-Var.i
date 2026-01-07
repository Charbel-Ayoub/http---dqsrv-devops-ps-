/*   File: insur\Claims\MotorClaims\MotorClm-Var.i
  Purpose: Define Motor Claims Parameters 

*/

&GLOBAL-DEFINE Sec-OD            LC_SecOD                          
&GLOBAL-DEFINE Sec-FIR           Lc_SecFir                  
&GLOBAL-DEFINE Sec-TFT           Lc_SecTft                  
&GLOBAL-DEFINE Sec-HLD           Lc_SecHLD                  
&GLOBAL-DEFINE Sec-PSG           Lc_SecPSG                  
&GLOBAL-DEFINE Sec-TPL           Lc_SecTPL                  
&GLOBAL-DEFINE Sec-BI            Lc_SecBI    
&GLOBAL-DEFINE Sec-MVH           Lc_SecMVH
&GLOBAL-DEFINE Item-Ded          Lc_ItemDed                 
&GLOBAL-DEFINE Item-SpDed        Lc_ItemSpDed               
&GLOBAL-DEFINE Item-CRT          Lc_ItemCRT                 
&GLOBAL-DEFINE Item-DEATH        Lc_ItemDEATH               
&GLOBAL-DEFINE Item-EVAL         Lc_ItemEVAL                
&GLOBAL-DEFINE Item-IND          Lc_ItemIND                 
&GLOBAL-DEFINE Item-LAB          Lc_ItemLAB                 
&GLOBAL-DEFINE Item-MEDIN        Lc_ItemMEDIN               
&GLOBAL-DEFINE Item-MEDOUT       Lc_ItemMEDOUT              
&GLOBAL-DEFINE Item-MIS          Lc_ItemMIS                 
&GLOBAL-DEFINE Item-SP           Lc_ItemSP                  
&GLOBAL-DEFINE Item-TOW          Lc_ItemTOW                 
&GLOBAL-DEFINE Item-XP           Lc_ItemXP                  
&GLOBAL-DEFINE Item-Leg          Lc_ItemLeg  
&GLOBAL-DEFINE Item-LabSp        Lc_ItemLabSp               
&GLOBAL-DEFINE Item-Recov        Lc_ItemRecov
&GLOBAL-DEFINE Item-EstFees      Lc_ItemEstFees
&GLOBAL-DEFINE Item-MedLeg       Lc_ItemMedLeg

DEF {1} SHARED VAR LC_SecOD        AS CHAR NO-UNDO. 
DEF {1} SHARED VAR Lc_SecFir       AS CHAR NO-UNDO.
DEF {1} SHARED VAR Lc_SecTft       AS CHAR NO-UNDO.
DEF {1} SHARED VAR Lc_SecHLD       AS CHAR NO-UNDO. 
DEF {1} SHARED VAR Lc_SecPSG       AS CHAR NO-UNDO. 
DEF {1} SHARED VAR Lc_SecTPL       AS CHAR NO-UNDO. 
DEF {1} SHARED VAR Lc_SecBI        AS CHAR NO-UNDO. 
DEF {1} SHARED VAR Lc_SecMVH       AS CHAR NO-UNDO. 
DEF {1} SHARED VAR Lc_ItemDed      AS CHAR NO-UNDO. 
DEF {1} SHARED VAR Lc_ItemSpDed    AS CHAR NO-UNDO. 
DEF {1} SHARED VAR Lc_ItemCRT      AS CHAR NO-UNDO.
DEF {1} SHARED VAR Lc_ItemDEATH    AS CHAR NO-UNDO.
DEF {1} SHARED VAR Lc_ItemEVAL     AS CHAR NO-UNDO.
DEF {1} SHARED VAR Lc_ItemIND      AS CHAR NO-UNDO.
DEF {1} SHARED VAR Lc_ItemLAB      AS CHAR NO-UNDO.
DEF {1} SHARED VAR Lc_ItemMEDIN    AS CHAR NO-UNDO.
DEF {1} SHARED VAR Lc_ItemMEDOUT   AS CHAR NO-UNDO.
DEF {1} SHARED VAR Lc_ItemMIS      AS CHAR NO-UNDO.
DEF {1} SHARED VAR Lc_ItemSP       AS CHAR NO-UNDO.
DEF {1} SHARED VAR Lc_ItemTOW      AS CHAR NO-UNDO.
DEF {1} SHARED VAR Lc_ItemXP       AS CHAR NO-UNDO.
DEF {1} SHARED VAR Lc_ItemLeg      AS CHAR NO-UNDO.
DEF {1} SHARED VAR Lc_ItemLabSp    AS CHAR NO-UNDO.
DEF {1} SHARED VAR Lc_ItemRecov    AS CHAR NO-UNDO.
DEF {1} SHARED VAR Lc_ItemEstFees  AS CHAR NO-UNDO.
DEF {1} SHARED VAR Lc_ItemMedLeg   AS CHAR NO-UNDO.

ASSIGN LC_SecOD           =     "OD"                                         
       Lc_SecFir          =     "FIR"                                        
       Lc_SecTft          =     "THF"                                        
       Lc_SecHLD          =     "HLD"                                        
       Lc_SecPSG          =     "PSG"                                        
       Lc_SecTPL          =     "TPL"                                        
       Lc_SecBI           =     "BI" 
       Lc_SecMVH          =     "MVH"
       Lc_ItemDed         =     "Ded"                                        
       Lc_ItemSpDed       =     "SpDed"                                      
       Lc_ItemCRT         =     "CRT"                                        
       Lc_ItemDEATH       =     "DEATH"                                      
       Lc_ItemEVAL        =     "EVAL"                                       
       Lc_ItemIND         =     "IND"                                        
       Lc_ItemLAB         =     "LAB"                                        
       Lc_ItemMEDIN       =     "MEDIN"                                      
       Lc_ItemMEDOUT      =     "MEDOUT"                                     
       Lc_ItemMIS         =     "MIS"                                        
       Lc_ItemSP          =     "SP"                                         
       Lc_ItemTOW         =     "TOW"                                        
       Lc_ItemXP          =     "XP"                                         
       Lc_ItemLeg         =     "LEG"  /*legal fees */    
       Lc_ItemLabSp       =     "LABSP"   
       LC_ItemRecov       =     "Recov"  
       Lc_ItemEstFees     =     "EFEES"         
       Lc_ItemMedLeg      =     "MLEG".

/* eof insur\prod\PLc_ItemMEDOUT A-var.i */
