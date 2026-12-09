function r = dwg_reflection(W, N)
%DWG_REFLECTION  Reflection function of an acmt dwg model: response to a p+ impulse at the anechoic input.
W.reset();
r = W.processInput([1, zeros(1, N-1)]);
W.reset();
end
