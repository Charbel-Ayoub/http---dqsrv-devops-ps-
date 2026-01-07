PROCEDURE CheckCession:
   IF CESSION.NetPremium = ? OR
      CESSION.Sum_at_Risk = ? OR
      CESSION.Sum_Insured  = ? OR
      CESSION.FacPct = ? OR
      CESSION.QsPct  = ? OR
      (CESSION.FacSAR + CESSION.QsSAR +
       CESSION.SnSAR[1] + CESSION.SnSAR[2] + CESSION.SnSAR[3] +
       CESSION.FoSAR[1] + CESSION.FoSAR[2] + CESSION.FoSAR[3] = 0)
      THEN RETURN "CHK-CSS-ERROR".
RETURN "".
END PROCEDURE.
