/*   File: insur\tech\TempStr.i
  Purpose: Product Strategy TEMP-TABLE Definition
*/
DEF {1} SHARED TEMP-TABLE TEMPSTR NO-UNDO
        FIELD T-Section    AS CHAR          /* Section Code */
        FIELD T-SecName    AS CHAR          /* Section Name */
        FIELD T-List       AS CHAR          /* Code,Value List */
        FIELD T-Value      AS CHAR          /* Runtime Entered Value */
        FIELD T-Type       AS CHAR          /* Type: Loading/Prem/Param */
        FIELD T-Premium    AS DEC           /* Runtime Premium */
        FIELD T-Loading    AS DEC           /* Runtime Loading % */
        FIELD T-Cover      AS CHAR          /* Cover when Type=Rate or Premium */
        FIELD T-SumInsured AS DEC           /* Runtime Sum Insured */
        FIELD T-CodList    AS CHAR          /* Codes List , separated */
        FIELD T-LblList    AS CHAR          /* Labels List | separated */
        FIELD T-ValList    AS CHAR          /* Values List , separated */
        FIELD T-RIPremium  AS DEC           /* Runtime R/I Premium */
    INDEX TEMPSTR IS UNIQUE PRIMARY
        T-Section.
