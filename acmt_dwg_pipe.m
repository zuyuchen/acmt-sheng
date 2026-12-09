function W = acmt_dwg_pipe(P, lossType)
%ACMT_DWG_PIPE  Digital-waveguide model of pipe P1 or P2 built with acmt's dwg class (Scavone).
%   W = acmt_dwg_pipe(P)              P from make_pipe / tune_pipe (P1: plain cylinder; P2: + closed hole)
%   W = acmt_dwg_pipe(P, 'invfreqz')  wall-loss filter fitted by invfreqz instead of acmt's default 'shelf'
%
%   Structure, from the reed end (anechoic, so the reed sees travelling waves) to the open end:
%     P1:  segment(L)
%     P2:  segment(z_hole) -> closed two-port tonehole (dwgTonehole: Lefebvre & Scavone 2012) -> segment(L - z_hole)
%   Each segment = round-trip delay line + wall-loss filter (dwgLosses, order 5)
%                  + fractional-delay filter (dwgFractionDelay, Lagrange, order 5).
%   Open end: unflanged reflectance filter (dwgRadiation, Silva et al. 2009, 2 zeros / 1 pole).
%   These are the settings of acmt's own examples (dwgex5, dwgex6).
%   P3 is not possible: the dwg class has no element for Kuang's rectangular tuning slot.
if ~isempty(P.slot)
    error('acmt_dwg_pipe: acmt''s dwg class has no tuning-slot element, so P3 cannot be built here.');
end
if nargin < 2, lossType = 'shelf'; end
lossOrder = 5;  if strcmp(lossType, 'invfreqz'), lossOrder = 3; end
c = sheng_constants();
W = dwg(c.fs, c.T);
W.setDefaults(struct('fracType', 'lagrange', 'fracOrder', 5, 'lossType', lossType, ...
                     'lossOrder', lossOrder, 'toneholeType', 'twoport'));
W.setLossFlag(1);
W.setFracDelayFlag(1);
if isempty(P.hole)
    W.addSegment(P.L, P.rp);
else
    zh = P.hole(1); rh = P.hole(2); th = P.hole(3);
    W.addSegment(zh, P.rp);
    W.addTonehole(rh, th, double(P.holeOpen), 'twoport');
    W.addSegment(P.L - zh, P.rp);
end
W.setOutputEnd(2, 2, 1);   % unflanged open end
W.setInputEnd(1);          % anechoic input: processInput / getNextPminus give p-
end
