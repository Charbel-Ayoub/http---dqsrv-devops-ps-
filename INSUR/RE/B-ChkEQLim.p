/*   File: insur\re\B-ChkEQLim.p
  Purpose: Runs in BATCH the insur\re\ChkEQLim.p
           Check R/I Path Earthquake Limits with IN-FORCE Portfolio:
           - Update the EQEXPOSUR Table, and
           - Log any Warnings about Excess by Location.
     NOTE: Will be Started using the BATCH Engine from the SYSCAL Table.
*/

{incl\sysvar.i}

DEF PARAMETER BUFFER SYSCAL FOR SYSCAL.

RUN insur\re\ChkEQLim.p.

RETURN "".
