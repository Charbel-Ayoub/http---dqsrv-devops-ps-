/** this .p File prits the receipts using a dummy version of Report builder ***/

DEF INPUT PARAM P_Prefix    AS CHAR    NO-UNDO.
DEF INPUT PARAM P_Filter    AS CHAR    NO-UNDO.
DEF INPUT PARAM P_Polserno  AS INT     NO-UNDO.
DEF INPUT PARAM P_Subserno  AS INT     NO-UNDO. 
DEF INPUT PARAM P_RepName   AS CHAR    NO-UNDO.

&SCOPED-DEFINE REP_NAME      "Receipts-New"
&SCOPED-DEFINE REP_LIB       "insur\reports\sna\reports0.prl"
&SCOPED-DEFINE REP_DEsc      "Printing Receipts"

DEF VAR LC_RepLib           AS CHAR    NO-UNDO.
DEF VAR LC_RepName          AS CHAR    NO-UNDO.
DEF VAR LC_Title            AS CHAR    NO-UNDO.
DEF VAR LC_OtherParameters  AS CHAR    NO-UNDO.
DEF VAR LI_Copies           AS INT     NO-UNDO.
DEF VAR LC_FilterType       AS CHAR    NO-UNDO.
DEF VAR LC_Filter           AS CHAR    NO-UNDO.

DEF VAR LC_Phd              AS CHAR    NO-UNDO.
DEF VAR LC_PName            AS CHAR    NO-UNDO.
DEF VAR LC_CAdr             AS CHAR    NO-UNDO.
DEF VAR LC_Adr              AS CHAR    NO-UNDO.
DEF VAR LC_Adr-Legal        AS CHAR    NO-UNDO.
DEF VAR LC_Adr-Legal2       AS CHAR    NO-UNDO.
DEF VAR LC_Tel              AS CHAR    NO-UNDO.
DEF VAR LC_PolicyNo         AS CHAR    NO-UNDO.
DEF VAR LC_AgtDesc          AS CHAR    NO-UNDO.
DEF VAR LC_Pin              AS CHAR    NO-UNDO.
DEF VAR LC_Receipt          AS CHAR    NO-UNDO.
DEF VAR LC_Ren              AS CHAR    NO-UNDO.
DEF VAR LC_Frq              AS CHAR    NO-UNDO.
DEF VAR LC_Exp1             AS CHAR    NO-UNDO.
DEF VAR LC_AgtCode          AS CHAR    NO-UNDO.
DEF VAR LC_End              AS CHAR    NO-UNDO.
DEF VAR LC_ColCode          AS CHAR    NO-UNDO.
DEF VAR LC_Premium          AS CHAR    NO-UNDO.
DEF VAR LC_Exp2             AS CHAR    NO-UNDO.
DEF VAR LC_Starting         AS CHAR    NO-UNDO.
DEF VAR LC_Net              AS CHAR    NO-UNDO.
DEF VAR LC_Total            AS CHAR    NO-UNDO.
DEF VAR LC_Amnt             AS CHAR    NO-UNDO.
DEF VAR LC_DueDate          AS CHAR    NO-UNDO.
DEF VAR LC_Refund           AS CHAR    NO-UNDO.
DEF VAR LC_WPin             AS CHAR    NO-UNDO.

DEF VAR Col_Ad              AS CHAR    NO-UNDO.
DEF VAR Col_Address         AS CHAR    NO-UNDO.
DEF VAR C_ColPh             AS CHAR    NO-UNDO.
DEF VAR C_ColPhone          AS CHAR    NO-UNDO.
DEF VAR Ad1                 AS CHAR    NO-UNDO.
DEF VAR Ad2                 AS CHAR    NO-UNDO.
DEF VAR Ad1-LEGAL           AS CHAR    NO-UNDO.
DEF VAR Ad2-LEGAL           AS CHAR    NO-UNDO.
DEF VAR Tel                 AS CHAR    NO-UNDO.
DEF VAR Tel2                AS CHAR    NO-UNDO.
DEF VAR Pr                  AS CHAR    NO-UNDO. 
DEF VAR Expsub              AS CHAR    NO-UNDO.
DEF VAR X                   AS CHAR    NO-UNDO.
DEF VAR Lc_Insured          AS CHAR    NO-UNDO INIT " " .
DEF VAR Seq                 AS DEC     NO-UNDO INIT 1 .    

DEF VAR Cnd1                AS LOG     NO-UNDO.
DEF VAR Cnd2                AS LOG     NO-UNDO.
DEF VAR Cnd3                AS LOG     NO-UNDO.
DEF VAR Cnd4                AS LOG     NO-UNDO. /*MirnaA*/ 
DEF VAR Condition           AS LOG     NO-UNDO.
DEF VAR Refund              AS LOG     NO-UNDO.
DEF VAR AvSub               AS LOG     NO-UNDO.
DEF VAR AvPol               AS LOG     NO-UNDO.
DEF VAR Flg                 AS LOG     NO-UNDO.


DEF BUFFER Poldates             FOR     DocDet.
DEF BUFFER Insured              FOR     Persons.
DEF BUFFER IntAgents            FOR     Agents.
DEF BUFFER LCY                  FOR     Currency.
DEF BUFFER WhoPays              FOR     Persons.
DEF BUFFER WhoPays-Renew        FOR     Persons.
DEF BUFFER Agents-Renew         FOR     Agents.
DEF BUFFER DefAddress           FOR     Address.
DEF BUFFER PersonsAgents        FOR     Persons.
DEF BUFFER PersonsIntAgents     FOR     Persons.
DEF BUFFER CollectorDEscription FOR     Persons.
DEF BUFFER WhoPaysAdr           FOR     Address.
DEF BUFFER Persons-Agents-Renew FOR     Persons.
DEF BUFFER WhopAd               FOR     Address.
DEF BUFFER InsPersons           FOR     Persons.

/*** Loop Begins Here ***/

IF P_Prefix = "03" THEN
    ASSIGN Flg = TRUE.
ELSE
    ASSIGN Flg = FALSE.

FOR EACH Docprint WHERE Docprint.DocType BEGINS P_Prefix
                    AND ((Flg = TRUE AND DocPrint.Pol_Serno = P_PolSerno
                                     AND Docprint.Sub_Serno = P_SubSerno ) 
                     OR Flg = FALSE  ) NO-LOCK,
    EACH Polcom     WHERE Docprint.Pol_Serno    = Polcom.Pol_Serno NO-LOCK,
    EACH Product    WHERE Docprint.Product      = Product.Product  NO-LOCK,
    EACH Persons    WHERE Persons.Pin           = Polcom.Pin:

    FIND PolDates   WHERE DocPrint.DocType       = PolDates.Doctype      /*PolDates */
                      AND DocPrint.Pol_serno     = PolDates .Pol_Serno
                      AND DocPrint.Sub_Serno     = PolDates .Sub_Serno
                      AND PolDates.Det_Section   = "A00" NO-LOCK NO-ERROR.
    
    FIND Subfyl     WHERE Subfyl.Sub_Serno       = DocPrint.Sub_Serno NO-LOCK NO-ERROR. /* Subfyl */
    
    FIND SysEnv     WHERE SysEnv.Co_no           = "01"  NO-LOCK NO-ERROR. /* SysEnv */
    
    FIND PolSpcl    WHERE DocPrint.Pol_Serno     = Polspcl.Pol_Serno    /* PolSpcl */
                      AND PolSpcl.RecType        = "P"
                      AND PolSpcl.RecNo          = 1
                      AND PolSpcl.UserDefined    = YES NO-LOCK NO-ERROR.
                    
    FIND Insured    WHERE Polcom.InsPin          = Insured.Pin NO-LOCK NO-ERROR. /* Insured */
    
    FIND Address    WHERE Address.Pin            = Polcom.Pin
                      AND Address.Adr_Seq        = Polcom.Adr_seq NO-LOCK NO-ERROR.
    
    FIND Currency   WHERE Polcom.Cur_code        = Currency.Cur_Code NO-LOCK NO-ERROR.
    
    IF AVAIL Subfyl AND (subfyl.sub_serno <> 0) THEN
        FIND Agents WHERE Subfyl.Agt_Code       = Agents.Agt_code NO-LOCK NO-ERROR.

    IF AVAIL Subfyl AND Subfyl.sub_serno <> 0   THEN
        FIND IntAgents  WHERE Subfyl.IntrodAgt  = IntAgents.Agt_Code NO-LOCK NO-ERROR.
    
    FIND Lcy        WHERE SysEnv.Base_Cur       = LCY.Cur_Code NO-LOCK NO-ERROR.
    
    FIND Collector  WHERE Polcom.Col_Code       = Collector.col_Code NO-LOCK NO-ERROR.

    IF AVAIL Subfyl AND Subfyl.Sub_Serno <> 0 THEN
        FIND WhoPays  WHERE Subfyl.Acc_Pin      = Whopays.Pin NO-LOCK NO-ERROR.
        
    FIND WhoPays-Renew WHERE Polcom.Acc_Pin     = Whopays-Renew.Pin     NO-LOCK NO-ERROR.    
    FIND Agents-Renew  WHERE Polcom.Agt_Code    = Agents-Renew.Agt_Code NO-LOCK NO-ERROR.

    IF AVAIL Subfyl AND Subfyl.Sub_Serno <> 0 THEN
        FIND Unpaid    WHERE Unpaid.ReferCod    = "Pol#"
                         AND Unpaid.SerialNo    = Subfyl.Sub_Serno  NO-LOCK NO-ERROR.
                    
    IF AVAIL Persons THEN
        FIND DefAddress WHERE Defaddress.Pin      = Persons.Pin
                          AND Defaddress.Adr_Seq  = Persons.Col_Adr NO-LOCK NO-ERROR.
                     
    IF AVAIL Agents THEN
        FIND PersonsAgents WHERE PersonsAgents.Pin = Agents.Pin NO-LOCK NO-ERROR.
    
    IF AVAIL IntAgents THEN
        FIND PersonsIntAgents WHERE PersonsIntAgents.Pin = IntAgents.Pin NO-LOCK NO-ERROR.
    
    IF AVAIL Collector THEN
        FIND CollectorDescription WHERE CollectorDescription.Pin = Collector.Pin NO-LOCK NO-ERROR.
    
    IF AVAIL Whopays THEN 
        FIND WhopaysAdr  WHERE WhopaysAdr.Pin     = Whopays.Pin
                           AND WhopaysAdr.Adr_Seq = Whopays.Col_Adr NO-LOCK NO-ERROR.
        
    IF AVAIL Agents-Renew THEN
        FIND Persons-Agents-Renew WHERE Persons-Agents-Renew.Pin = Agents-Renew.Pin NO-LOCK NO-ERROR.
        
    IF AVAIL Whopays-Renew THEN
        FIND WhopAd  WHERE WhopAd.Pin     = Whopays-Renew.Pin
                       AND WhopAd.Adr_Seq = Whopays-Renew.Col_Adr NO-LOCK NO-ERROR.        
    
    ASSIGN Condition = IF AVAIL SubFyl THEN
                            IF (( INT(Sub_Type) = 1 OR INT(Sub_Type) = 3 ) AND 
                                    POLCOM.Pay_Frq = "Y" AND SUBSTR(STRING(Policy_Seq,"9999"),3,2) = "00" AND 
                                    FC_Net <> 0 ) OR 
                                (DOCPRINT.Sub_SerNo = 0 AND Proposal = POLCOM.Endors_No) THEN TRUE 
                            ELSE FALSE
                       ELSE FALSE.
    
    ASSIGN Cnd1      = IF AVAIL SubFyl THEN 
                        IF condition = FALSE AND FC_Total >=0 AND 
                          NOT(DOCPRINT.Sub_SerNo = 0 AND Proposal = POLCOM.Endors_No) THEN TRUE 
                        ELSE FALSE
                       ELSE FALSE.
    
    ASSIGN Cnd2     = IF AVAIL Subfyl THEN 
                        IF Condition = TRUE AND FC_Total >= 0 
                            AND NOT(DOCPRINT.Sub_SerNo = 0 AND Proposal = POLCOM.Endors_No) THEN TRUE 
                        ELSE FALSE
                     ELSE FALSE.
    
    ASSIGN Cnd3     = IF NOT(cnd1 OR cnd2 ) AND (DOCPRINT.Sub_SerNo = 0 AND Proposal = POLCOM.Endors_No) THEN TRUE ELSE FALSE.
    ASSIGN Cnd4     = IF AVAIL SubFyl THEN  
                      (IF INT(Subfyl.Sub_Type) = 1 
                          AND Subfyl.FC_Net = 0 
                          AND POLCOM.Endors_No <> Subfyl.Endors_no THEN TRUE ELSE FALSE)
                     ELSE FALSE.
    /*non technical amendment , do not print the frequency of payment on the receipt . request no 4775*/
    
    ASSIGN Refund   = IF AVAIL SubFyl THEN 
                            IF FC_Total < 0 THEN TRUE ELSE FALSE
                      ELSE FALSE .  
    
    IF AVAIL WhopAd THEN 
       IF TRIM(WhopAd.Adr_Phone[1]) <> "" OR WhopAd.Adr_Phone[2] <> "" OR WhopAd.Adr_Phone[3] <> "" THEN  
        ASSIGN C_ColPh = " Tel:" + WhopAd.Adr_Phone[1] + IF WhopAd.Adr_Phone[2] <> "" THEN " " ELSE ""  
               C_ColPh = C_ColPh  + WhopAd.Adr_phone[2] + IF WhopAd.Adr_Phone[3] <> "" THEN " " ELSE "" 
               C_ColPh = C_ColPh  + WhopAd.Adr_phone[2] .
       ELSE ASSIGN C_ColPh = " ".
    ELSE ASSIGN C_ColPh = " ".    
    
    IF AVAIL WhopAd THEN   
        IF WhopAd.Adr_Line1 = ? THEN ASSIGN Col_Ad = " ".
        ELSE ASSIGN Col_Ad = WhopAd.CoName + IF WhopAd.CoName <> "" THEN "~n" ELSE "" 
                    Col_Ad = Col_Ad + " " + WhopAd.Adr_Line1 + IF TRIM((WhopAd.Adr_Line1 + WhopAd.Adr_Line2)) <> "" AND WhopAd.Adr_Line1 <> "" 
                                           THEN " - " ELSE ""
                    Col_Ad = Col_Ad + WhopAd.Adr_Line2 + IF (WhopAd.Adr_Line1 + WhopAd.Adr_Line2) <> "" 
                                                             AND WhopAd.Adr_Line3 <> " " THEN " - " ELSE ""
                    Col_Ad = Col_Ad + WhopAd.Adr_Line3 /*+ C_ColPh */ .
    ELSE ASSIGN Col_Ad = " ".

    IF AVAIL WhopaysAdr THEN 
        IF TRIM(WhopaysAdr.Adr_Phone[1]) <> "" OR TRIM(WhopaysAdr.Adr_Phone[2]) <> ""
           OR TRIM(WhopaysAdr.Adr_Phone[3]) <> "" THEN 
           ASSIGN C_ColPhone = " Tel:"  + WhopaysAdr.Adr_Phone[1] + IF WhopaysAdr.Adr_Phone[2] <> "" THEN " " ELSE "" 
                  C_ColPhone = C_ColPhone + WhopaysAdr.Adr_Phone[2] + IF WhopaysAdr.Adr_Phone[3] <> "" THEN " " ELSE ""
                  C_ColPhone = C_ColPhone + WhopaysAdr.Adr_Phone[3].
        ELSE ASSIGN C_ColPhone = " ".
    ELSE ASSIGN C_ColPhone = " ".
                                  
    IF AVAIL WhopaysAdr THEN 
        IF WhopaysAdr.Adr_Line1 = ? THEN ASSIGN Col_Address = " ".
       ELSE ASSIGN Col_Address = WhopaysAdr.CoName + IF WhopaysAdr.CoName <> "" THEN "~n" ELSE "" 
                   Col_Address = Col_Address + WhopaysAdr.Adr_Line1 + IF (WhopaysAdr.Adr_Line1 + WhopaysAdr.Adr_Line2) <> "" 
                                                                            AND WhopaysAdr.Adr_Line2 <> "" THEN " - " ELSE "" 
                    Col_Address = Col_Address + WhopaysAdr.Adr_Line2 + IF (WhopaysAdr.Adr_Line1 + WhopaysAdr.Adr_Line2 ) <> "" 
                                                                           AND WhopaysAdr.Adr_Line3 <> "" THEN " - " ELSE "" 
                    Col_Address = Col_Address + WhopaysAdr.Adr_Line3 /*+ C_ColPhone */.
    ELSE ASSIGN Col_Address = " ".                        
                              
    ASSIGN Tel          = IF AVAIL Address THEN 
                            (IF (TRIM(ADDRESS.Adr_Phone[1]) <> "" OR TRIM(ADDRESS.Adr_Phone[2]) <> "" OR TRIM(ADDRESS.Adr_Phone[3]) <> "" ) THEN 
                                ("Tel:" + ADDRESS.Adr_Phone[1] + "  " + ADDRESS.Adr_Phone[2] + "  " + ADDRESS.Adr_Phone[3] )ELSE (" "))
                          ELSE " ".        

    ASSIGN Tel2         = IF AVAIL DefAddress THEN 
                            IF(TRIM(DEFADDRESS.Adr_Phone[1]) <> "" OR TRIM(DEFADDRESS.Adr_Phone[2]) <> "" OR TRIM(DEFADDRESS.Adr_Phone[3]) <> "" ) THEN 
                                ("Tel:" + DEFADDRESS.Adr_Phone[1] + "  " + DEFADDRESS.Adr_Phone[2] + "  " + DEFADDRESS.Adr_Phone[3]) ELSE (" ")
                          ELSE " ".        
    
    IF AVAIL ADDRESS THEN DO:
        ASSIGN Ad1 = ADDRESS.CoName + IF (ADDRESS.CoName <> ? OR TRIM(ADDRESS.CoName)<> "") THEN "~n" ELSE "" 
               Ad1 = ad1 + ADDRESS.Adr_Line1 + IF (ADDRESS.Adr_Line1 + ADDRESS.Adr_Line2<> "" AND ADDRESS.Adr_Line1 <> "" ) THEN CHR(10) ELSE "" 
               Ad1 = Ad1 + ADDRESS.Adr_Line2 + IF( (ADDRESS.Adr_Line1<> "" OR ADDRESS.Adr_Line2 <> "") AND ADDRESS.Adr_Line3 <> "" ) THEN " - " ELSE ""
               Ad1 = Ad1 + ADDRESS.Adr_Line3 + IF (TRIM(tel) <> "") THEN  CHR (10) + Tel ELSE "" 
               Ad1 = Ad1 + IF(TRIM(ADDRESS.Adr_Pobox)<>"") THEN CHR(10)  + "Po-Box : " + ADDRESS.Adr_Pobox ELSE "".
        ASSIGN Ad1-legal = ADDRESS.CoName + IF (ADDRESS.CoName <> ? OR TRIM(ADDRESS.CoName)<> "") THEN "~n" ELSE "" 
               Ad1-legal = ad1-legal + ADDRESS.Adr_Line1 + IF (ADDRESS.Adr_Line1 + ADDRESS.Adr_Line2<> "" AND ADDRESS.Adr_Line1 <> "" ) THEN "-" ELSE "" 
               Ad1-legal = Ad1-legal + ADDRESS.Adr_Line2 + IF( (ADDRESS.Adr_Line1<> "" OR ADDRESS.Adr_Line2 <> "") AND ADDRESS.Adr_Line3 <> "" ) THEN " - " ELSE ""
               Ad1-legal = Ad1-legal + ADDRESS.Adr_Line3 .

    END.           
    ELSE ASSIGN Ad1 = " " Ad1-legal = " ".
    IF AVAIL DEFADDRESS THEN 
        ASSIGN Ad2 = DEFADDRESS.CoName +  IF(DEFADDRESS.CoName<>"") THEN "~n" ELSE ""  
               Ad2 = Ad2 + DEFADDRESS.Adr_Line1  + IF(DEFADDRESS.Adr_Line1 <> "" AND DEFADDRESS.Adr_Line2 <> "") THEN CHR(10) ELSE ""  
               Ad2 = Ad2 + DEFADDRESS.Adr_Line2 + IF( (DEFADDRESS.Adr_Line1<> "" OR DEFADDRESS.Adr_Line2 <> "") and DEFADDRESS.Adr_Line3<>"") THEN " - " ELSE ""
               Ad2 = Ad2 + DEFADDRESS.Adr_Line3 + IF (TRIM (tel2) <> "") THEN  CHR(10) + Tel2 ELSE ""
               Ad2 = Ad2 + IF(TRIM(DEFADDRESS.Adr_Pobox) <> "") THEN CHR(10)  + "Po-Box: " + DEFADDRESS.Adr_Pobox ELSE ""
              Ad2-legal = DEFADDRESS.CoName + IF (DEFADDRESS.CoName <> ? OR TRIM(DEFADDRESS.CoName)<> "") THEN "~n" ELSE "" 
              Ad2-legal = Ad2-legal + DEFADDRESS.Adr_Line1 + IF (DEFADDRESS.Adr_Line1 + DEFADDRESS.Adr_Line2<> "" AND DEFADDRESS.Adr_Line1 <> "" ) THEN "-" ELSE "" 
              Ad2-legal = Ad2-legal + DEFADDRESS.Adr_Line2 + IF( (DEFADDRESS.Adr_Line1<> "" OR DEFADDRESS.Adr_Line2 <> "") AND DEFADDRESS.Adr_Line3 <> "" ) THEN " - " ELSE ""
              Ad2-legal = Ad2-legal + DEFADDRESS.Adr_Line3 .
    ELSE ASSIGN Ad2 = " " Ad2-legal = " ".

    ASSIGN Expsub       = IF (AVAIL SubFyl AND FC_Total <> 0) THEN 
                            IF Subfyl.Expiry <> ? THEN STRING(SUBFYL.Expiry,"99/99/9999") ELSE " "
                          ELSE " "
           Expsub       = (IF PRODUCT.ALProduct AND AVAIL SubFyl AND SUBFYL.FC_Net = 0 THEN " " ELSE Expsub).                 .
           /* If ALP and non tech. amd. , don't print receipt expiry */

    IF  AVAIL Subfyl THEN 
        IF NOT ( INT(Sub_Type) = 1   AND SUBSTR(STRING(Policy_Seq,"9999"),3,2) <> "00") THEN DO:
            IF SUBFYL.Pay_Frq = "Y" THEN Pr = "Year".  ELSE 
                IF SUBFYL.Pay_Frq = "H" THEN Pr = "Semester". 
                ELSE 
                    IF SUBFYL.Pay_Frq = "Q" THEN Pr = "Quarter".
                    ELSE 
                        IF SUBFYL.Pay_Frq = "M" THEN Pr = "Month".
                        ELSE " " .
        END.
        ELSE Pr = "Period".
    ELSE Pr = " ". 

    ASSIGN LC_Insured = " ".
    
    IF Polcom.Pin <> Polcom.InsPin THEN DO:
        FIND InsPersons WHERE InsPersons.Pin = Polcom.InsPin NO-LOCK NO-ERROR.
        IF AVAIL InsPersons THEN DO:
            ASSIGN LC_Insured = InsPersons.FirstName + " " + InsPersons.Father + " " + InsPersons.Family. 
        END.
    END.   
        
    ASSIGN Lc_Phd       = IF Docprint.Sub_serno = 0 AND Polcom.Proposal = Polcom.Endors_no 
                            AND AVAIL Whopays-Renew THEN Whopays-Renew.FirstName + " " + Whopays-Renew.Family
                          ELSE 
                          IF AVAIL Whopays THEN Whopays.FirstName  + " " + Whopays.Family ELSE ""
           Lc_Pname     = Polcom.PolicyName
           Lc_PolicyNo  = Polcom.Product + "/"  + IF ((Polcom.Product BEGINS "V" OR Polcom.Product BEGINS "K" ) AND Polcom.FirstInception <> ?) THEN SUBSTRING(STRING(YEAR(Polcom.FirstInception),"9999"),3,2) + "/"  ELSE  
                                                        IF (Polcom.Product BEGINS "V" OR Polcom.Product BEGINS "K" ) THEN SUBSTRING(STRING(YEAR(Polcom.Inception),"9999"),3,2) + "/" ELSE ""
           Lc_PolicyNo = lc_Policyno + STRING(polcom.Policy_no,">>>>>>>9")
           Lc_CAdr      = IF Docprint.Sub_Serno = 0 AND Polcom.Proposal = Polcom.Endors_No THEN Col_Ad ELSE Col_Address 
           Lc_Adr       = IF TRIM(ad1) <> "" THEN ad1 ELSE ad2
           Lc_Adr-LEGAL = IF TRIM(ad1-Legal) <> "" THEN ad1-Legal ELSE ad2-Legal
           Lc_Tel       = IF TRIM(tel) <> "" THEN tel ELSE tel2
           Lc_AgtDesc   = IF (DOCPRINT.Sub_SerNo = 0 AND Proposal = POLCOM.Endors_No) AND AVAILABLE Persons-Agents-Renew THEN 
                            PERSONS-Agents-Renew.FirstName + " " + PERSONS-Agents-Renew.Family 
                            ELSE 
                            IF AVAIL PersonsAgents THEN PersonsAgents.FirstName  + " " + PersonsAgents.Family
                            ELSE " "
           Lc_Pin       = STRING(Polcom.Pin,">>>>>>>9")
           Lc_Receipt   = IF AVAIL Subfyl AND (SUBFYL.Endors_No <> 0) THEN STRING(SUBFYL.Endors_No,">>>>>>>9") ELSE
                          IF (DOCPRINT.Sub_SerNo = 0 AND Proposal = POLCOM.Endors_No) THEN
                             STRING(Proposal,">>>>>>>9") ELSE " "
           Lc_Ren       = IF AVAIL subfyl AND (subfyl.sub_serno <> 0) THEN
                            STRING(MONTH(SUBFYL.Inception),"99") + "-" + STRING(YEAR(SUBFYL.Inception),"9999") + "/" + SUBFYL.Pay_Frq
                          ELSE STRING(MONTH(Polcom.Inception),"99") + "-" +  STRING(YEAR(Polcom.Inception),"9999") + "/" + Polcom.Pay_Frq
           Lc_Ren       = (IF Lc_Ren = ? THEN " " ELSE Lc_Ren)
           Lc_Frq       = IF cnd2 THEN
                            IF AVAIL Subfyl AND (SUBFYL.Pay_Frq = "Y") THEN "Year" ELSE "  "
                          ELSE "  "
           Lc_Exp1      = IF AVAIL Subfyl AND FC_Total <> 0 AND cnd2 AND TRIM(STRING(SUBFYL.Expiry,"99/99/9999")) <> "" THEN STRING(SUBFYL.Expiry,"99/99/9999") ELSE " "
           Lc_AgtCode   = IF cnd3 AND AVAIL Agents-Renew THEN Agents-Renew.Agt_Code ELSE IF AVAIL Agents THEN Agents.Agt_Code ELSE " "
           Lc_End       = IF AVAIL subfyl AND (SUBFYL.Endors_No <> 0 ) AND TRIM(STRING(SUBFYL.Endors_No,">>>>>>>>>>>>9")) <> "" THEN STRING(SUBFYL.Endors_No,">>>>>>>>>>>>9") ELSE " "
           Lc_ColCode   = IF (cnd1 OR cnd2) AND AVAIL unpaid AND TRIM(Unpaid.Col_Code) <> "" THEN Unpaid.Col_Code 
                          ELSE IF TRIM(POLCOM.Col_Code) <> "" THEN POLCOM.Col_Code 
                                ELSE IF TRIM(POLCOM.Agt_Code) <> "" THEN TRIM(POLCOM.Agt_Code) ELSE " ".
    ASSIGN 
           Lc_Premium   =    IF Cnd4 THEN "" ELSE /*MirnaA*/ 
                             IF (cnd1 OR cnd3) AND POLCOM.Pay_Frq = "Y" THEN "Year" ELSE 
                             IF (cnd1 OR cnd3) AND POLCOM.Pay_Frq = "S" THEN "Single Premium" ELSE 
                             IF (cnd1 OR cnd3) AND POLCOM.Pay_Frq = "M" THEN "Month" ELSE 
                             IF (cnd1 OR cnd3) AND POLCOM.Pay_Frq = "Q" THEN "Quarter" ELSE 
                             IF (cnd1 or cnd3) and POLCOM.Pay_Frq = "H" THEN "Semester" ELSE 
                             IF cnd2 THEN Pr ELSE " " 
           
           Lc_Exp2      = IF (cnd1 OR cnd2) THEN ExpSub ELSE 
                            IF cnd3 THEN STRING(Polcom.Next_Premium,"99/99/9999") ELSE " "
           Lc_Starting  = IF (cnd1 OR cnd2 OR refund) AND AVAIL subfyl THEN STRING(Subfyl.Inception,"99/99/9999") 
                          ELSE IF cnd3 THEN STRING(Polcom.Inception,"99/99/9999") ELSE " "
           Lc_Starting  = (IF Lc_Starting = ? THEN " " ELSE Lc_Starting)
           Lc_Net       = IF (cnd1 OR cnd2 ) AND AVAIL Subfyl THEN STRING(Subfyl.Fc_Net,"->>>,>>>,>>9.99") 
                          ELSE IF cnd3 THEN STRING(Polcom.Net_Frq,"->>>,>>>,>>9.99") ELSE " " 
           Lc_Total     = IF (cnd1 OR cnd2 OR Refund) AND AVAIL Subfyl THEN
                            STRING(ABS(SubFyl.Fc_Total),">>>,>>>,>>9.99") + " " + Currency.Cur_Short
                          ELSE IF (cnd3) THEN ENTRY(9,Details,"|") + " " + Currency.Cur_Short
                               ELSE " "
           Lc_Amnt      = IF TRIM(lc_Total) <> "" THEN "# " + TRIM(lc_total) + " #" ELSE " "            
           Lc_Amnt      = IF refund THEN lc_Amnt + CHR(10) + "     R E F U N D     " ELSE Lc_Amnt 
           Lc_DueDate   = IF (cnd1 OR cnd2 OR Refund) AND AVAIL Subfyl THEN 
                            STRING(SubFyl.Inception,"99/99/9999") 
                          ELSE IF (cnd3) THEN STRING(Polcom.Inception,"99/99/9999")
                               ELSE " "   
           Lc_DueDate   = (IF Lc_DueDate = ? THEN " " ELSE Lc_DueDate)                                    
           Lc_Refund    = IF refund THEN "   R E F U N D   " ELSE ""
           Lc_WPin      = IF (cnd1 OR cnd2 OR refund) AND AVAIL whopays THEN STRING(Whopays.Pin,">>>>>>>9") ELSE IF cnd3 THEN STRING(whopays-renew.pin,">>>>>>>9") ELSE " " .
           
           IF (polcom.pay_mode = "C" OR polcom.pay_mode = "A") OR (AVAIL subfyl AND subfyl.sub_status = "U") THEN DO:
            CREATE DocDet.
            ASSIGN DocDet.DocType        = DocPrint.DocType
                   DocDet.Pol_Serno      = DocPrint.Pol_Serno
                   DocDet.Sub_Serno      = DocPrint.Sub_Serno
                   DocDet.Det_Section    = "HDR"
                   DocDet.Det_Seq        = Seq
                   DocDet.Det_Fld1       = Lc_Phd + "|" + Lc_PName + "|" + Lc_PolicyNo + "|" + Lc_Pin
                                           + "|" + Lc_Receipt + "|" + Lc_Ren + "|" + Lc_Insured + "|" + lc_WPin
                   DocDet.Det_Fld2       = Lc_CAdr
                   DocDet.Det_Fld3       = Lc_AgtDesc + "|" + Lc_Frq + "|" + Lc_Exp1 + "|" + Lc_AgtCode + "|"
                                           + Lc_End + "|" + Lc_ColCode + "|" + Lc_Premium
                   DocDet.Det_Fld4       = Lc_Exp2 + "|" + Lc_Starting + "|" + Lc_Net + "|" + Lc_Total + "|" + 
                                           Lc_Amnt + "|" + Lc_DueDate  + "|" + 
                                            IF Docprint.Sub_Serno = 0 AND Polcom.Proposal = Polcom.Endors_No THEN C_ColPH ELSE C_Colphone
                   Docdet.DEt_Fld6       = IF refund THEN " " ELSE "X"
                   DocDet.Det_Fld5       = TRIM(Lc_Adr)
                   DocDet.Det_Fld7       = TRIM(Lc_Adr-legal)
                   DocDet.Det_Fld8       = TRIM(Lc_Tel)
                   Seq                   = Seq + 1.
           END. 
 
 END.

/* Call Report Builder Engine */
ASSIGN
     LC_RepLib = {&REP_LIB}
/*     LC_RepName = {&REP_NAME} */
     LC_RepName = P_RepName
     LC_Title = {&Rep_Desc}
     LC_OtherParameters = '' 
     LI_Copies = 0 /* Set to 0 to enable the user to choose */ 
     LC_FilterType = "O" /* O=Override   E=Entire report  S=use report filter   ?=get input from user */ 
     /*lc_filter = if not flg then "docprint.doctype begins '" + p_prefix + "'" 
                 else "docprint.doctype begins '" + p_prefix + "'" + " and DocPrint.Pol_serno = " + string(P_Polserno) + " and Docprint.Sub_Serno = " + string(P_SubSerno) .
   */
    /*marie 27/9/2004*/
       lc_filter = IF NOT flg THEN "docprint.doctype begins '" + p_prefix + "'" 
                 ELSE "docprint.doctype = '" + p_prefix + "'" + " and DocPrint.Pol_serno = " + STRING(P_Polserno) + " and Docprint.Sub_Serno = " + STRING(P_SubSerno) .
    /*     MESSAGE "Library:" LC_RepLib SKIP
                 "Report:"  LC_RepName  SKIP(1)
                 "Filter:"  LC_Filter. 
      */              
     RUN UTIL\r-print.w (LC_RepLib, LC_RepName, LC_Title, LC_FilterType, LC_Filter, LC_OtherParameters, LI_Copies).

FOR EACH Docprint WHERE Docprint.DocType BEGINS P_Prefix 
                    AND ( (Flg = TRUE AND DocPrint.Pol_serno = P_Polserno AND Docprint.Sub_Serno = P_SubSerno ) 
                     OR Flg = FALSE) NO-LOCK,
    EACH DocDet OF Docprint :
    DELETE DocDet.
END.
 
RETURN "".
   
