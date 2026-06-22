function dydz=mkfunc(t,q,M,m,e,w,I_G,L,k2,c)

[m_prime,m_prime_dot]=mass(t);
k1_t=k1(t);

M_mat=[(M+m+m_prime),0
    0,        I_G];
c_mat=[(c+m_prime_dot),0
    0             ,0];
k=[(k1_t+k2),         (k1_t-k2)*(L/2)
    (k1_t-k2)*(L/2)   (k1_t+k2)*((L^2)/4)];
Q=[m*e*w^2*cos(w*t);0];

positions=[q(1);q(2)];
velocities=[q(3);q(4)];

accelerations=M_mat\(Q-c_mat*velocities-k*positions);

dydz=[q(3);
      q(4);
      accelerations(1);
      accelerations(2)];
end
