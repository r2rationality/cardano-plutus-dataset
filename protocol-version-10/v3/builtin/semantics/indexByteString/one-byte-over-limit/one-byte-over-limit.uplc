(program 1.0.0
  [(lam twice
     [(builtin indexByteString)
      [(builtin consByteString) (con integer 127) [twice [twice [twice [(builtin replicateByte) (con integer 8192) (con integer 165)]]]]]
      (con integer 0)])
   (lam b [(builtin appendByteString) b b])])
