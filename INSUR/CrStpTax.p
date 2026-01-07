/*     File: insur\CrStpTax.p
    Purpose: Create STamps/Tax on Agent's A/c
*/

DEF PARAMETER BUFFER SUBFYL  FOR SUBFYL.
DEF INPUT PARAMETER  PD_StpTaxFC AS DEC   NO-UNDO.
DEF INPUT PARAMETER  PD_StpTaxLC AS DEC   NO-UNDO.

DO TRANSACTION
   ON ERROR  UNDO,  RETURN "CRSTPTAX"
   ON ENDKEY UNDO,  RETURN "CRSTPTAX"
   ON STOP   UNDO,  RETURN "CRSTPTAX"
   ON QUIT   UNDO,  RETURN "CRSTPTAX":

   CREATE COMFILE.
   ASSIGN COMFILE.Agt_Code    = SUBFYL.Agt_Code
          COMFILE.Cur_Code    = SUBFYL.Cur_Code
          COMFILE.RecType     = "4"      /* Tax / Stamps */
          COMFILE.ComSerNo    = SUBFYL.Sub_SerNo
          COMFILE.ComStatus   = "U"
          COMFILE.PolYear     = 0
          COMFILE.PolDuration = 0
          COMFILE.ComValue    = (YEAR(TODAY) * 100) + MONTH(TODAY)
          COMFILE.FC_ComAmt   = - PD_StpTaxFC
          COMFILE.LC_ComAmt   = - PD_StpTaxLC
          COMFILE.FC_Discount = 0
          COMFILE.LC_Discount = 0
          COMFILE.ComType     = ""      /* N/A */
          COMFILE.ComRate     = 0
          COMFILE.IntRate     = 0
          COMFILE.OvrRate     = 0
          COMFILE.AppliedRate = 0
          COMFILE.SrcAgt      = SUBFYL.Agt_Code.
END.
RETURN "".
