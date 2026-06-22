function dydt = system_dynamics(t,y,M,m,c,ct,IG,L,k,kt,g)
    q = [y(1); y(3)];
    dq = [y(2); y(4)];

    M_mat = [(M+m),              (m*L*cos(q(2)));
             (m*L*cos(q(2))),    (m*L^2+IG)];
         
    C = [c, 0;
         0, ct];
     
    K = [k, 0;
         0, kt];
     
    Ft = force(t,q,dq);
    Tt = torque(t,q,dq,m,g,L);
    
    F_vec = [Ft; Tt];
    
    q_ddot = M_mat \ (F_vec - C*dq - K*q);

    dydt = [y(2); q_ddot(1); y(4); q_ddot(2)];
end