/* Additional Stamps applicable for NISR ONLY */
   IF GC_CoDir = "NISR" THEN DO:
      RUN lib\nisr\AddStamps.p (BUFFER SUBFYL).
   END.
