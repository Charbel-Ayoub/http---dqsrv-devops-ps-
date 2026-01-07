find claims where claims.ClaimSerNo = 171998.
assign CLAIMS.ClaimPaid[1]  = CLAIMS.ClaimEval[1] 
       CLAIMS.ClaimEval[2]  = CLAIMS.ClaimPaid[2]
       CLAIMS.ClaimEval[3]  = CLAIMS.ClaimPaid[3].
for each claimri where CLAIMRI.ClaimSerNo = claims.ClaimSerNo:
assign CLAIMri.ClaimPaid  = CLAIMri.ClaimEval.
end.
      
