/*    File: insur\re\reports\ComAdjust.i
   Purpose: Compute Commission Adjustments
  Specific: ADIR
      Date: 28/03/2002
*/
DEF TEMP-TABLE T-COMADJ  NO-UNDO
    field Product       like POLCOM.Product
    field Policy_No     like POLCOM.Policy_No
    field Policy_Seq    like POLCOM.Policy_Seq
    field Pol_SerNo     like POLCOM.Pol_SerNo
    field TermYears     as int format ">9"
    field NetPremium    like RICESS.NetPremium
    field QShare        like RICESS.QSPrem
    field Surplus        like RICESS.QSPrem
    index comadj      is primary Pol_SerNo.
