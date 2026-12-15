(program 1.0.0
  [(lam twice
     [(builtin indexByteString)
      [twice [twice [twice [(builtin replicateByte) (con integer 8192) (con integer 165)]]]]
      (con integer 65535)])
   (lam b [(builtin appendByteString) b b])])
