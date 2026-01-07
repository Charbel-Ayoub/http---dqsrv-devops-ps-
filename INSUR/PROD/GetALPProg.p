/*   File: insur\prod\GetALPProg.p
  Purpose: Get ALP Program to RUN.
*/

DEF PARAMETER BUFFER PRODUCT FOR PRODUCT.
DEF OUTPUT PARAMETER cProgram AS CHAR NO-UNDO.
{incl\sysvar.i}
{incl\DQ-LOOKUP.i}

cProgram = DQ-LOOKUP("ALP", PRODUCT.ProductScope, "", "=,").

RETURN "".

/* eof insur\prod\GetALPProduct.p */
