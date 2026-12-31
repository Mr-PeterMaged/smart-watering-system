function [t,v] = tdr_trace(theta,ec,noise,o)
%TDR_TRACE  Reflection seen by a time-domain reflectometry probe in soil.
% theta: water content; ec: conductivity of the soil water, dS/m; noise: rms, V. A fast voltage step
% travels down a 15 cm open-ended probe and comes back later in wetter soil. Solved in the frequency domain.
if nargin<4, o = struct(); end, d = struct('L',0.15,'Zair',220,'Z0',50,'tr',0.25e-9,'dt',20e-12,'n',4096); for f = fieldnames(o)', d.(f{1}) = o.(f{1}); end
e = 3.03+9.3*theta+146*theta^2-76.7*theta^3; s = max(0,ec*0.1*(1.45*theta^2+0.1*theta))+0.002;             % Topp permittivity; bulk conductivity, S/m (Rhoades)
f = (0:d.n/2)'/(d.n*d.dt); f(1) = 1; e2 = e-1j*(s./(2*pi*f*8.854e-12)+0.02*e*f/1e9); Z = d.Zair./sqrt(e2); g = 1j*2*pi*f.*sqrt(e2)/2.998e8; S = (Z.*coth(g*d.L)-d.Z0)./(Z.*coth(g*d.L)+d.Z0);
t = (0:d.n-1)'*d.dt; T0 = 2e-9; T1 = d.n*d.dt/2; x = 0.5*(erf((t-T0)/(d.tr/1.8))-erf((t-T0-T1)/(d.tr/1.8))); X = fft(x); Y = X(1:d.n/2+1).*S; Y(1) = real(X(1)*S(1)); Y(end) = real(Y(end)); y = ifft([Y;conj(Y(end-1:-1:2))],'symmetric'); k = 1:round(16e-9/d.dt); t = t(k)-T0; v = y(k)+noise*randn(numel(k),1);
end
