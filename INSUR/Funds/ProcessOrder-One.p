/* 
    Processe Order records to ORDTRN from ORDHDR and ORDDET Table 
    Author: Antoine Jabbour  on 8/12/2001
*/

Define NEW SHARED temp-table T-ORDTRN   no-undo LIKE ORDTRN.
Define NEW SHARED temp-table T-ORDDET   no-undo LIKE ORDDET.
Define NEW SHARED temp-table T-ORDPLACE no-undo LIKE ORDPLACE.

{insur\funds\ProcessOrder.i "ONE"}
