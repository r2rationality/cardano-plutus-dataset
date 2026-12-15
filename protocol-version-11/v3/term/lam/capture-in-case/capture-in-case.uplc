(program 1.1.0 [(lam x (lam z (case (constr 0 x) (lam y (constr 1 y x z)) (error)))) (con integer 42)])
