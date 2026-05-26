function dydt = beam_dyn(t, y, M, C, K, t_force, noise_vec, n, L)
    F_t = excitation_force(t, t_force, noise_vec);
    
    Q = zeros(n, 1);
    for i = 1:n
        Q(i) = F_t * sin(i * pi * (L/4) / L);
    end
         
    q = y(1:n);      
    q_dot = y(n+1:2*n);  
    
    q_ddot = M \ (Q - C*q_dot - K*q);
    dydt = [q_dot; q_ddot];
end
