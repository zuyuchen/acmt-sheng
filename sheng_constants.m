function c = sheng_constants()
%SHENG_CONSTANTS  Physical constants, reed parameters, model options and assumed pipe geometry.
%   Air properties come from acmt's thermoConstants (Scavone). Reed values: Hikichi, Osaka &
%   Itakura (2003), Table II. Pipe geometry marked "assumed" is not published by Kuang et al. (2016).
persistent cached
if ~isempty(cached), c = cached; return; end
setup_acmt();

c.T        = 20;                       % air temperature (deg C)
[c.c0, c.rho] = thermoConstants(c.T);  % speed of sound (m/s) and air density (kg/m^3), acmt
c.fs       = 48000;                    % sample rate (Hz)

% acmt model options
c.lossType  = 1;                           % sectionLosses: 1 = standard TMM boundary-layer losses
c.radType   = 'kuang';      % open top end: 'kuang' = Kuang's Z_L (text after Eq. 8), or any acmt radiation.m type,
                            % e.g. 'unflanged-silva-noncausal'
c.holeModel = 'Kuang2016';  % finger hole: 'Kuang2016' = Kuang Eqs. 14-15 as printed, or an acmt tmmTonehole
                            % model, e.g. 'Lefebvre2012'

% reed (Hikichi Table II)
c.reed.L      = 10e-3;     % length (m)
c.reed.W      = 2e-3;      % width (m)
c.reed.h      = 0.3e-3;    % thickness (m)
c.reed.b      = 0.01e-3;   % gap between reed and plate (m)
c.reed.Q      = 35;        % quality factor (value Hikichi found to fit best)
c.reed.fr     = 470;       % natural frequency (Hz)
c.reed.rho_r  = 8e3;       % brass density (kg/m^3)
c.reed.alpha_m = 0;        % additional mass rate
c.reed.Cc     = 0.61;      % flow contraction coefficient
c.reed.x0     = 0;         % initial (rest) displacement of the tip; Hikichi assumes 0 for the sho

% pipe
c.fp   = 353;              % target first input-impedance peak (Hz): Hikichi's "ichi" pipe
c.rp   = 3.5e-3;           % bore radius (m), Hikichi Table II
c.hole = [0.02, 1.5e-3, 1.5e-3];    % finger hole [position from reed, radius, height = wall] (m) -- assumed
c.slot_hs = 24e-3;  c.slot_ws = 5e-3;  c.slot_tw = 1.5e-3;   % slot height, width, wall (m) -- assumed, hs/ws = 4.8 as in Kuang
c.Ltop = 0.05;             % pipe length above the slot centre (m) -- assumed
c.Z0   = c.rho * c.c0 / (pi * c.rp^2);
cached = c;
end
