/* 
    Processe Order records to ORDTRN from ORDHDR and ORDDET Table 
    Author: Antoine Jabbour  on 8/12/2001
*/

Define SHARED temp-table T-ORDTRN   no-undo LIKE ORDTRN.
Define SHARED temp-table T-ORDDET   no-undo LIKE ORDDET.
Define SHARED temp-table T-ORDPLACE no-undo LIKE ORDPLACE.

{insur\funds\ProcessOrder.i "ALL"}

