%% ========================================================================
% AE167 Final Project
% SR-71 / Pratt & Whitney J58 Simplified Propulsion Model
%
% Christian Lawrence Ramos
%
% Description:
% This MATLAB script models a simplified SR-71/J58 propulsion system as a
% turbojet with afterburner. The code calculates station temperatures,
% station pressures, ram compression ratios, inlet pressure recovery,
% fuel-air ratio, specific thrust, TSFC, Mach sweep performance, dry vs
% afterburning behavior, compressor pressure ratio sensitivity, and an
% estimated best operating Mach number.
%
% Notes:
% - All units are SI.
% - Air is modeled as a calorically perfect gas.
% - The real J58 inlet spike, shock train, bypass system, and nozzle
%   scheduling are simplified.
% - The ramjet-like boost model after M0 = 2.2 is used as a sensitivity
%   comparison, not a fully validated physical inlet/bypass model.
%% ========================================================================

clear; clc; close all;

%% ========================================================================
% MASTER INPUTS
% ========================================================================

% Gas properties
p.gamma = 1.4;
p.cp = 1005;                 % J/(kg*K)
p.R = 287;                   % J/(kg*K)

% Fuel property
p.h_PR = 43e6;               % J/kg, approximate heating value of jet fuel

% Baseline flight condition
p.M0 = 3.3;                  % Freestream Mach number
p.T0 = 216.65;               % K, approximate ambient temperature near high altitude
p.P0 = 2500;                 % Pa, approximate ambient pressure near high altitude

% Engine design inputs
p.pi_c = 4.0;                % Compressor pressure ratio
p.Tt4 = 1600;                % K, main burner exit / turbine inlet temperature
p.Tt7 = 2200;                % K, afterburner exit / nozzle inlet total temperature

% Component pressure ratios
p.pi_d  = 1.00;              % Inlet / diffuser pressure recovery
p.pi_b  = 1.00;              % Main burner pressure ratio
p.pi_ab = 1.00;              % Afterburner pressure ratio
p.pi_n  = 0.97;              % Non-ideal nozzle total pressure ratio

% Component efficiencies
p.eta_b  = 1.00;             % Main burner efficiency
p.eta_ab = 1.00;             % Afterburner efficiency
p.eta_n  = 0.95;             % Nozzle efficiency

% Simplified non-ideal nozzle total-temperature ratio
p.tau_n = 0.98;              % Tt9 / Tt7

% Mass flow rate used for thrust calculations
p.mdot_air = 150;            % kg/s

% Smooth ramjet-like correction settings
p.M_start = 2.2;             % Mach number where correction begins
p.M_end = 3.3;               % Mach number where correction reaches full value
p.boost_max = 0.275;         % Final thrust boost amount at M_end
p.fuel_boost_max = 0.088;    % Final fuel-air boost amount at M_end

%% ========================================================================
% COLORS
% ========================================================================

blue   = [0.00 0.20 0.90];
red    = [0.90 0.00 0.00];
orange = [1.00 0.45 0.00];

%% ========================================================================
% BASELINE STATION CALCULATION AT M0 = 3.3
% ========================================================================

base = evalCycle(p.M0, p.pi_c, true, p);

% Print station values
fprintf('===== STATION TEMPERATURES =====\n');
fprintf('T0   = %.2f K\n', base.T0);
fprintf('Tt0  = %.2f K\n', base.Tt0);
fprintf('Tt2  = %.2f K\n', base.Tt2);
fprintf('Tt3  = %.2f K\n', base.Tt3);
fprintf('Tt4  = %.2f K\n', base.Tt4);
fprintf('Tt5  = %.2f K\n', base.Tt5);
fprintf('Tt7  = %.2f K\n', base.Tt7);
fprintf('Tt9  = %.2f K\n', base.Tt9);
fprintf('T9   = %.2f K\n\n', base.T9);

fprintf('===== STATION PRESSURES =====\n');
fprintf('P0   = %.2f Pa\n', base.P0);
fprintf('Pt0  = %.2f Pa\n', base.Pt0);
fprintf('Pt2  = %.2f Pa\n', base.Pt2);
fprintf('Pt3  = %.2f Pa\n', base.Pt3);
fprintf('Pt4  = %.2f Pa\n', base.Pt4);
fprintf('Pt5  = %.2f Pa\n', base.Pt5);
fprintf('Pt7  = %.2f Pa\n', base.Pt7);
fprintf('Pt9  = %.2f Pa\n', base.Pt9);
fprintf('P9   = %.2f Pa\n\n', base.P9);

fprintf('===== PERFORMANCE VALUES =====\n');
fprintf('Fuel-air ratio, f       = %.5f\n', base.f);
fprintf('Afterburner f_AB        = %.5f\n', base.f_AB);
fprintf('Total fuel-air ratio    = %.5f\n', base.f_total);
fprintf('V0                      = %.2f m/s\n', base.V0);
fprintf('V9                      = %.2f m/s\n', base.V9);
fprintf('Specific thrust         = %.2f N/(kg/s)\n', base.specific_thrust);
fprintf('TSFC                    = %.8e kg/(N*s)\n', base.TSFC);

%% ========================================================================
% SECTION 1: ENGINE STATION MODEL
% ========================================================================

%% FIGURE 1: SR-71 / J58 STATION FLOW DIAGRAM

figure('Color','w');
hold on; axis equal; grid off;
set(gca,'Color','w','XColor','k','YColor','k');

title('SR-71 / J58 Simplified Station Flow Diagram', ...
    'Color','k','FontWeight','bold','FontSize',16);

y0 = -0.25;

% Main flow line
plot([0 8],[y0 y0],'-','Color',blue,'LineWidth',4);

% Component blocks without labels
rectangle('Position',[0.30 y0-0.35 1.00 0.70], ...
    'EdgeColor','k','LineWidth',2,'FaceColor',[0.95 0.95 0.95]);

rectangle('Position',[1.60 y0-0.40 0.90 0.80], ...
    'EdgeColor','k','LineWidth',2,'FaceColor',[0.85 1.00 0.85]);

rectangle('Position',[2.80 y0-0.40 0.90 0.80], ...
    'EdgeColor','k','LineWidth',2,'FaceColor',[1.00 0.88 0.88]);

rectangle('Position',[4.00 y0-0.40 0.90 0.80], ...
    'EdgeColor','k','LineWidth',2,'FaceColor',[0.85 1.00 0.85]);

rectangle('Position',[5.20 y0-0.40 1.00 0.80], ...
    'EdgeColor','k','LineWidth',2,'FaceColor',[1.00 0.92 0.78]);

patch([6.50 7.80 7.80 6.50], ...
      [y0-0.30 y0-0.60 y0+0.60 y0+0.30], ...
      [1.00 0.92 0.78], ...
      'EdgeColor','k','LineWidth',2);

% Station markers and labels
stations = {'0','t0','t2','t3','t4','t5','t7','t9','9'};
xStations = [0.00 0.50 1.40 2.60 3.80 5.00 6.30 7.20 8.00];

stationLabelYOffset = -0.18;

for i = 1:length(xStations)
    plot(xStations(i),y0,'ko','MarkerFaceColor','k','MarkerSize',6);
    text(xStations(i), y0 + stationLabelYOffset, stations{i}, ...
        'HorizontalAlignment','center', ...
        'Color','k','FontWeight','bold','FontSize',10);
end

% Flow arrow
quiver(0.10,-1.05,7.40,0,0, ...
    'Color',blue,'LineWidth',2.5,'MaxHeadSize',0.12);

text(3.80,-1.25,'Flow Direction', ...
    'HorizontalAlignment','center','Color','k', ...
    'FontWeight','bold','FontSize',12);

% Simplified bypass / ramjet-like path
plot([2.20 5.70],[0.75 0.75],'--','Color',orange,'LineWidth',3);

text(3.95,0.95,'Simplified J58 bypass / ramjet-like flow path', ...
    'HorizontalAlignment','center','Color',orange, ...
    'FontWeight','bold','FontSize',10);

text(3.95,1.17,'Activated in simplified model for M_0 \geq 2.2', ...
    'HorizontalAlignment','center','Color','k','FontSize',10);

xlim([-0.30 8.40]);
ylim([-1.45 1.40]);
set(gca,'XTick',[]);
set(gca,'YTick',[]);
box on;

%% FIGURE 2: T-s DIAGRAM OF MODELED CYCLE

figure('Color','w');
hold on; grid on; box on;
set(gca,'Color','w','XColor','k','YColor','k','GridColor',[0.8 0.8 0.8]);

title('T-s Diagram of Modeled Turbojet with Afterburner Cycle', ...
    'Color','k','FontWeight','bold','FontSize',14);

xlabel('Entropy Group','Color','k');
ylabel('Temperature, T [K]','Color','k');

% Entropy-group locations
s0 = 1.0;
s1 = 2.0;
s2 = 3.2;
s3 = 4.5;

% Individual state locations
x0   = s0;
xt0  = s1 - 0.22;
xt2  = s1;
xt3  = s1 + 0.22;
xt4  = s2 - 0.10;
xt5  = s2 + 0.10;
xt7  = s3 - 0.20;
xt9  = s3;
x9   = s3;

% Plot cycle segments
plot([x0 xt0],[base.T0 base.Tt0],'-o','Color',blue,'LineWidth',2.5, ...
    'MarkerFaceColor','w','MarkerEdgeColor','k','MarkerSize',7);

plot([xt0 xt2],[base.Tt0 base.Tt2],'-o','Color',blue,'LineWidth',2.5, ...
    'MarkerFaceColor','w','MarkerEdgeColor','k','MarkerSize',7);

plot([xt2 xt3],[base.Tt2 base.Tt3],'-o','Color',blue,'LineWidth',2.5, ...
    'MarkerFaceColor','w','MarkerEdgeColor','k','MarkerSize',7);

plot([xt3 xt4],[base.Tt3 base.Tt4],'-o','Color',red,'LineWidth',2.5, ...
    'MarkerFaceColor','w','MarkerEdgeColor','k','MarkerSize',7);

plot([xt4 xt5],[base.Tt4 base.Tt5],'-o','Color',blue,'LineWidth',2.5, ...
    'MarkerFaceColor','w','MarkerEdgeColor','k','MarkerSize',7);

plot([xt5 xt7],[base.Tt5 base.Tt7],'-o','Color',red,'LineWidth',2.5, ...
    'MarkerFaceColor','w','MarkerEdgeColor','k','MarkerSize',7);

plot([xt7 xt9],[base.Tt7 base.Tt9],'-o','Color',blue,'LineWidth',2.5, ...
    'MarkerFaceColor','w','MarkerEdgeColor','k','MarkerSize',7);

plot([xt9 x9],[base.Tt9 base.T9],'-o','Color',blue,'LineWidth',2.5, ...
    'MarkerFaceColor','w','MarkerEdgeColor','k','MarkerSize',7);

% Labels
text(x0-.2,     base.T0+20,   'T_{0}',    'Color','k','FontWeight','bold','FontSize',10);
text(xt0-.4,    base.Tt0+20,  'T_{t0}',   'Color','k','FontWeight','bold','FontSize',10);
text(xt2+0.2,   base.Tt2-20,  'T_{t2}',   'Color','k','FontWeight','bold','FontSize',10);
text(xt3-0.4,   base.Tt3+20,  'T_{t3}',   'Color','k','FontWeight','bold','FontSize',10);
text(xt4+0.2,   base.Tt4+5,   'T_{t4}',   'Color','k','FontWeight','bold','FontSize',10);
text(xt5+0.4,   base.Tt5-10,  'T_{t5}',   'Color','k','FontWeight','bold','FontSize',10);
text(xt7-0.4,   base.Tt7-20,  'T_{t7}',   'Color','k','FontWeight','bold','FontSize',10);
text(xt9+0.4,   base.Tt9+5,   'T_{t9}',   'Color','k','FontWeight','bold','FontSize',10);
text(x9+0.4,    base.T9+5,    'T_{9}',    'Color','k','FontWeight','bold','FontSize',10);

set(gca,'XTick',[s0 s1 s2 s3], ...
        'XTickLabel',{'s_0','s_1','s_2','s_3'});

xlim([0.5 5.0]);

Tvals_fig2 = [base.T0 base.Tt0 base.Tt2 base.Tt3 base.Tt4 base.Tt5 base.Tt7 base.Tt9 base.T9];
ylimWithPadding(Tvals_fig2, 0.12);

%% FIGURE 3: TEMPERATURE VS ENGINE STATION

figure('Color','w');
hold on; grid on; box on;
set(gca,'Color','w','XColor','k','YColor','k','GridColor',[0.8 0.8 0.8]);

title('Temperature vs Engine Station', ...
    'Color','k','FontWeight','bold','FontSize',14);

xlabel('Engine Station','Color','k');
ylabel('Temperature [K]','Color','k');

stationLabels_T = {'0','t0','t2','t3','t4','t5','t7','t9','9'};
T_plot = [base.T0 base.Tt0 base.Tt2 base.Tt3 base.Tt4 base.Tt5 base.Tt7 base.Tt9 base.T9];
xT = 1:length(T_plot);

plot(xT,T_plot,'-o','Color',blue,'LineWidth',2.5, ...
    'MarkerFaceColor','w','MarkerEdgeColor','k','MarkerSize',7);

set(gca,'XTick',xT,'XTickLabel',stationLabels_T);
xtickangle(0);
ylimWithPadding(T_plot, 0.12);

%% FIGURE 4: PRESSURE VS ENGINE STATION

figure('Color','w');
hold on; grid on; box on;
set(gca,'Color','w','XColor','k','YColor','k','GridColor',[0.8 0.8 0.8]);

title('Pressure vs Engine Station', ...
    'Color','k','FontWeight','bold','FontSize',14);

xlabel('Engine Station','Color','k');
ylabel('Pressure [Pa]','Color','k');

stationLabels_P = {'0','t0','t2','t3','t4','t5','t7','t9','9'};
P_plot = [base.P0 base.Pt0 base.Pt2 base.Pt3 base.Pt4 base.Pt5 base.Pt7 base.Pt9 base.P9];
xP = 1:length(P_plot);

plot(xP,P_plot,'-o','Color',blue,'LineWidth',2.5, ...
    'MarkerFaceColor','w','MarkerEdgeColor','k','MarkerSize',7);

set(gca,'XTick',xP,'XTickLabel',stationLabels_P);
xtickangle(0);
ylimWithPadding(P_plot, 0.12);

%% ========================================================================
% SECTION 2: RAM COMPRESSION AND INLET BEHAVIOR
% ========================================================================

M_sweep = linspace(0, 3.3, 150);

tau_r_sweep = 1 + ((p.gamma - 1)/2).*M_sweep.^2;
pi_r_sweep = tau_r_sweep.^(p.gamma/(p.gamma - 1));

inlet_recovery_baseline = p.pi_d.*ones(size(M_sweep));
inlet_recovery_j58 = zeros(size(M_sweep));

for i = 1:length(M_sweep)
    M_current = M_sweep(i);

    if M_current < p.M_start
        inlet_recovery_j58(i) = p.pi_d;
    else
        inlet_recovery_j58(i) = p.pi_d*(1 - 0.18*(M_current - p.M_start));
    end
end

%% FIGURE 5: RAM TEMPERATURE RATIO VS MACH NUMBER

figure('Color','w');
hold on; grid on; box on;
set(gca,'Color','w','XColor','k','YColor','k','GridColor',[0.8 0.8 0.8]);

title('Ram Temperature Ratio vs Mach Number', ...
    'Color','k','FontWeight','bold','FontSize',14);

xlabel('Mach Number, M_0','Color','k');
ylabel('Ram Temperature Ratio, \tau_r','Color','k');

plot(M_sweep,tau_r_sweep,'-','Color',blue,'LineWidth',2.5);

xline(p.M_start,'--','Color',red,'LineWidth',1.8);
text(p.M_start+0.03, min(tau_r_sweep)+0.15, 'M_0 = 2.2', ...
    'Color',red,'FontWeight','bold','FontSize',10);

plot(p.M0,base.tau_r,'o','MarkerFaceColor','w','MarkerEdgeColor','k','MarkerSize',7);
text(p.M0-0.45,base.tau_r+0.12,'M_0 = 3.3', ...
    'Color','k','FontWeight','bold','FontSize',10);

xlim([0 3.5]);
ylimWithPadding(tau_r_sweep, 0.12);

%% FIGURE 6: RAM PRESSURE RATIO VS MACH NUMBER

figure('Color','w');
hold on; grid on; box on;
set(gca,'Color','w','XColor','k','YColor','k','GridColor',[0.8 0.8 0.8]);

title('Ram Pressure Ratio vs Mach Number', ...
    'Color','k','FontWeight','bold','FontSize',14);

xlabel('Mach Number, M_0','Color','k');
ylabel('Ram Pressure Ratio, \pi_r','Color','k');

plot(M_sweep,pi_r_sweep,'-','Color',blue,'LineWidth',2.5);

xline(p.M_start,'--','Color',red,'LineWidth',1.8);
text(p.M_start+0.03, min(pi_r_sweep)+2, 'M_0 = 2.2', ...
    'Color',red,'FontWeight','bold','FontSize',10);

plot(p.M0,base.pi_r,'o','MarkerFaceColor','w','MarkerEdgeColor','k','MarkerSize',7);
text(p.M0-0.45,base.pi_r+3,'M_0 = 3.3', ...
    'Color','k','FontWeight','bold','FontSize',10);

xlim([0 3.5]);
ylimWithPadding(pi_r_sweep, 0.12);

%% FIGURE 7: INLET PRESSURE RECOVERY VS MACH NUMBER

figure('Color','w');
hold on; grid on; box on;
set(gca,'Color','w','XColor','k','YColor','k','GridColor',[0.8 0.8 0.8]);

title('Inlet Pressure Recovery vs Mach Number', ...
    'Color','k','FontWeight','bold','FontSize',14);

xlabel('Mach Number, M_0','Color','k');
ylabel('Inlet Pressure Recovery, P_{t2}/P_{t0}','Color','k');

plot(M_sweep,inlet_recovery_baseline,'-','Color',blue,'LineWidth',2.5);
plot(M_sweep,inlet_recovery_j58,'-','Color',red,'LineWidth',2.5);

xline(p.M_start,'--','Color',red,'LineWidth',1.8);
text(p.M_start+0.03,0.88,'M_0 = 2.2', ...
    'Color',red,'FontWeight','bold','FontSize',10);

plot(p.M0,inlet_recovery_baseline(end),'o','MarkerFaceColor','w','MarkerEdgeColor','k','MarkerSize',7);
plot(p.M0,inlet_recovery_j58(end),'o','MarkerFaceColor','w','MarkerEdgeColor','k','MarkerSize',7);

text(p.M0-0.55,inlet_recovery_j58(end)-0.04,'M_0 = 3.3', ...
    'Color','k','FontWeight','bold','FontSize',10);

formatLegend(legend('Baseline Model','J58-Like Inlet Loss Model','Location','best'));

xlim([0 3.5]);
ylim([0.70 1.08]);

%% ========================================================================
% SECTION 3: ENGINE PERFORMANCE SWEEP WITH SMOOTH RAMJET-LIKE BOOST
% ========================================================================

M_sweep_perf = linspace(0.1, 3.3, 150);

thrust_baseline_sweep = zeros(size(M_sweep_perf));
thrust_boost_sweep = zeros(size(M_sweep_perf));

specific_thrust_baseline_sweep = zeros(size(M_sweep_perf));
specific_thrust_boost_sweep = zeros(size(M_sweep_perf));

TSFC_baseline_sweep = zeros(size(M_sweep_perf));
TSFC_boost_sweep = zeros(size(M_sweep_perf));

f_total_baseline_sweep = zeros(size(M_sweep_perf));
f_total_boost_sweep = zeros(size(M_sweep_perf));

for i = 1:length(M_sweep_perf)
    M_current = M_sweep_perf(i);

    current = evalCycle(M_current, p.pi_c, true, p);
    [boost_factor, fuel_boost_factor] = smoothBoost(M_current, p);

    f_total_boosted = current.f_total*fuel_boost_factor;

    specific_thrust_boosted = boost_factor*((1 + f_total_boosted)*current.V9 - current.V0);
    thrust_boosted = p.mdot_air*specific_thrust_boosted;
    TSFC_boosted = f_total_boosted/specific_thrust_boosted;

    thrust_baseline_sweep(i) = current.thrust;
    thrust_boost_sweep(i) = thrust_boosted;

    specific_thrust_baseline_sweep(i) = current.specific_thrust;
    specific_thrust_boost_sweep(i) = specific_thrust_boosted;

    TSFC_baseline_sweep(i) = current.TSFC;
    TSFC_boost_sweep(i) = TSFC_boosted;

    f_total_baseline_sweep(i) = current.f_total;
    f_total_boost_sweep(i) = f_total_boosted;
end

%% FIGURE 8: THRUST VS MACH NUMBER

figure('Color','w');
hold on; grid on; box on;
set(gca,'Color','w','XColor','k','YColor','k','GridColor',[0.8 0.8 0.8]);

title('Thrust vs Mach Number', ...
    'Color','k','FontWeight','bold','FontSize',14);

xlabel('Mach Number, M_0','Color','k');
ylabel('Thrust, F [N]','Color','k');

plot(M_sweep_perf,thrust_baseline_sweep,'-','Color',blue,'LineWidth',2.5);
plot(M_sweep_perf,thrust_boost_sweep,'-','Color',red,'LineWidth',2.5);

markMachLines(p.M_start, p.M0, thrust_boost_sweep(end), ...
    min(thrust_baseline_sweep), max(thrust_boost_sweep), red);

formatLegend(legend('Baseline Model','Ramjet-Like Boost Model','Location','best'));

xlim([0 3.5]);
ylimWithPadding([thrust_baseline_sweep thrust_boost_sweep], 0.12);

%% FIGURE 9: SPECIFIC THRUST VS MACH NUMBER

figure('Color','w');
hold on; grid on; box on;
set(gca,'Color','w','XColor','k','YColor','k','GridColor',[0.8 0.8 0.8]);

title('Specific Thrust vs Mach Number', ...
    'Color','k','FontWeight','bold','FontSize',14);

xlabel('Mach Number, M_0','Color','k');
ylabel('Specific Thrust, F/mdot_a [N/(kg/s)]','Color','k');

plot(M_sweep_perf,specific_thrust_baseline_sweep,'-','Color',blue,'LineWidth',2.5);
plot(M_sweep_perf,specific_thrust_boost_sweep,'-','Color',red,'LineWidth',2.5);

markMachLines(p.M_start, p.M0, specific_thrust_boost_sweep(end), ...
    min(specific_thrust_baseline_sweep), max(specific_thrust_boost_sweep), red);

formatLegend(legend('Baseline Model','Ramjet-Like Boost Model','Location','best'));

xlim([0 3.5]);
ylimWithPadding([specific_thrust_baseline_sweep specific_thrust_boost_sweep], 0.12);

%% FIGURE 10: TSFC VS MACH NUMBER

figure('Color','w');
hold on; grid on; box on;
set(gca,'Color','w','XColor','k','YColor','k','GridColor',[0.8 0.8 0.8]);

title('TSFC vs Mach Number', ...
    'Color','k','FontWeight','bold','FontSize',14);

xlabel('Mach Number, M_0','Color','k');
ylabel('TSFC [kg/(N*s)]','Color','k');

plot(M_sweep_perf,TSFC_baseline_sweep,'-','Color',blue,'LineWidth',2.5);
plot(M_sweep_perf,TSFC_boost_sweep,'-','Color',red,'LineWidth',2.5);

xline(p.M_start,'--','Color',red,'LineWidth',1.8);
text(p.M_start+0.03, min([TSFC_baseline_sweep TSFC_boost_sweep]) + ...
    0.20*(max([TSFC_baseline_sweep TSFC_boost_sweep]) - min([TSFC_baseline_sweep TSFC_boost_sweep])), ...
    'M_0 = 2.2','Color',red,'FontWeight','bold','FontSize',10);

plot(p.M0,TSFC_baseline_sweep(end),'o','MarkerFaceColor','w','MarkerEdgeColor','k','MarkerSize',7);
plot(p.M0,TSFC_boost_sweep(end),'o','MarkerFaceColor','w','MarkerEdgeColor','k','MarkerSize',7);

text(p.M0-0.55,TSFC_baseline_sweep(end), ...
    'M_0 = 3.3','Color','k','FontWeight','bold','FontSize',10);

formatLegend(legend('Baseline Model','Ramjet-Like Boost Model','Location','best'));

xlim([0 3.5]);
ylimWithPadding([TSFC_baseline_sweep TSFC_boost_sweep], 0.12);

%% FIGURE 11: FUEL-AIR RATIO VS MACH NUMBER

figure('Color','w');
hold on; grid on; box on;
set(gca,'Color','w','XColor','k','YColor','k','GridColor',[0.8 0.8 0.8]);

title('Fuel-Air Ratio vs Mach Number', ...
    'Color','k','FontWeight','bold','FontSize',14);

xlabel('Mach Number, M_0','Color','k');
ylabel('Total Fuel-Air Ratio, f_{total}','Color','k');

plot(M_sweep_perf,f_total_baseline_sweep,'-','Color',blue,'LineWidth',2.5);
plot(M_sweep_perf,f_total_boost_sweep,'-','Color',red,'LineWidth',2.5);

markMachLines(p.M_start, p.M0, f_total_boost_sweep(end), ...
    min(f_total_baseline_sweep), max(f_total_boost_sweep), red);

formatLegend(legend('Baseline Model','Ramjet-Like Boost Model','Location','best'));

xlim([0 3.5]);
ylimWithPadding([f_total_baseline_sweep f_total_boost_sweep], 0.12);

%% ========================================================================
% SECTION 4: AFTERBURNER COMPARISON AND DESIGN SENSITIVITY
% ========================================================================

M_sweep_ab = linspace(0.1, 3.3, 150);

thrust_dry_baseline_sweep = zeros(size(M_sweep_ab));
thrust_dry_boost_sweep = zeros(size(M_sweep_ab));

thrust_ab_baseline_sweep = zeros(size(M_sweep_ab));
thrust_ab_boost_sweep = zeros(size(M_sweep_ab));

TSFC_dry_baseline_sweep = zeros(size(M_sweep_ab));
TSFC_dry_boost_sweep = zeros(size(M_sweep_ab));

TSFC_ab_baseline_sweep = zeros(size(M_sweep_ab));
TSFC_ab_boost_sweep = zeros(size(M_sweep_ab));

for i = 1:length(M_sweep_ab)
    M_current = M_sweep_ab(i);

    dry = evalCycle(M_current, p.pi_c, false, p);
    ab = evalCycle(M_current, p.pi_c, true, p);

    [boost_factor, fuel_boost_factor] = smoothBoost(M_current, p);

    % Dry boosted values
    dry_f_boosted = dry.f_total*fuel_boost_factor;
    dry_specific_boosted = boost_factor*((1 + dry_f_boosted)*dry.V9 - dry.V0);
    dry_thrust_boosted = p.mdot_air*dry_specific_boosted;
    dry_TSFC_boosted = dry_f_boosted/dry_specific_boosted;

    % Afterburning boosted values
    ab_f_boosted = ab.f_total*fuel_boost_factor;
    ab_specific_boosted = boost_factor*((1 + ab_f_boosted)*ab.V9 - ab.V0);
    ab_thrust_boosted = p.mdot_air*ab_specific_boosted;
    ab_TSFC_boosted = ab_f_boosted/ab_specific_boosted;

    thrust_dry_baseline_sweep(i) = dry.thrust;
    thrust_dry_boost_sweep(i) = dry_thrust_boosted;

    thrust_ab_baseline_sweep(i) = ab.thrust;
    thrust_ab_boost_sweep(i) = ab_thrust_boosted;

    TSFC_dry_baseline_sweep(i) = dry.TSFC;
    TSFC_dry_boost_sweep(i) = dry_TSFC_boosted;

    TSFC_ab_baseline_sweep(i) = ab.TSFC;
    TSFC_ab_boost_sweep(i) = ab_TSFC_boosted;
end

%% FIGURE 12: THRUST DRY VS AFTERBURNING

figure('Color','w');
hold on; grid on; box on;
set(gca,'Color','w','XColor','k','YColor','k','GridColor',[0.8 0.8 0.8]);

title('Thrust: Dry vs Afterburning', ...
    'Color','k','FontWeight','bold','FontSize',14);

xlabel('Mach Number, M_0','Color','k');
ylabel('Thrust, F [N]','Color','k');

plot(M_sweep_ab,thrust_dry_baseline_sweep,'--','Color',blue,'LineWidth',2.0);
plot(M_sweep_ab,thrust_ab_baseline_sweep,'--','Color',red,'LineWidth',2.0);
plot(M_sweep_ab,thrust_dry_boost_sweep,'-','Color',blue,'LineWidth',2.5);
plot(M_sweep_ab,thrust_ab_boost_sweep,'-','Color',red,'LineWidth',2.5);

markMachLines(p.M_start, p.M0, thrust_ab_boost_sweep(end), ...
    min(thrust_dry_baseline_sweep), max(thrust_ab_boost_sweep), red);

formatLegend(legend('Dry Baseline','Afterburning Baseline', ...
    'Dry Boosted','Afterburning Boosted','Location','best'));

xlim([0 3.5]);
ylimWithPadding([thrust_dry_baseline_sweep thrust_dry_boost_sweep ...
    thrust_ab_baseline_sweep thrust_ab_boost_sweep], 0.12);

%% FIGURE 13: TSFC DRY VS AFTERBURNING

figure('Color','w');
hold on; grid on; box on;
set(gca,'Color','w','XColor','k','YColor','k','GridColor',[0.8 0.8 0.8]);

title('TSFC: Dry vs Afterburning', ...
    'Color','k','FontWeight','bold','FontSize',14);

xlabel('Mach Number, M_0','Color','k');
ylabel('TSFC [kg/(N*s)]','Color','k');

plot(M_sweep_ab,TSFC_dry_baseline_sweep,'--','Color',blue,'LineWidth',2.0);
plot(M_sweep_ab,TSFC_ab_baseline_sweep,'--','Color',red,'LineWidth',2.0);
plot(M_sweep_ab,TSFC_dry_boost_sweep,'-','Color',blue,'LineWidth',2.5);
plot(M_sweep_ab,TSFC_ab_boost_sweep,'-','Color',red,'LineWidth',2.5);

xline(p.M_start,'--','Color',red,'LineWidth',1.8);
text(p.M_start+0.03, min([TSFC_dry_boost_sweep TSFC_ab_boost_sweep]) + ...
    0.20*(max([TSFC_dry_baseline_sweep TSFC_ab_baseline_sweep]) - ...
    min([TSFC_dry_boost_sweep TSFC_ab_boost_sweep])), ...
    'M_0 = 2.2','Color',red,'FontWeight','bold','FontSize',10);

plot(p.M0,TSFC_dry_boost_sweep(end),'o','MarkerFaceColor','w','MarkerEdgeColor','k','MarkerSize',7);
plot(p.M0,TSFC_ab_boost_sweep(end),'o','MarkerFaceColor','w','MarkerEdgeColor','k','MarkerSize',7);

text(p.M0-0.55,TSFC_ab_baseline_sweep(end), ...
    'M_0 = 3.3','Color','k','FontWeight','bold','FontSize',10);

formatLegend(legend('Dry Baseline','Afterburning Baseline', ...
    'Dry Boosted','Afterburning Boosted','Location','best'));

xlim([0 3.5]);
ylimWithPadding([TSFC_dry_baseline_sweep TSFC_dry_boost_sweep ...
    TSFC_ab_baseline_sweep TSFC_ab_boost_sweep], 0.12);

%% FIGURE 14: THRUST SENSITIVITY VS COMPRESSOR PRESSURE RATIO

pi_c_sweep = linspace(1.5, 8.0, 150);

thrust_pi_c_baseline_sweep = zeros(size(pi_c_sweep));
thrust_pi_c_boost_sweep = zeros(size(pi_c_sweep));

[boost_factor_sens, fuel_boost_factor_sens] = smoothBoost(p.M0, p);

for i = 1:length(pi_c_sweep)
    current = evalCycle(p.M0, pi_c_sweep(i), true, p);

    f_total_boosted = current.f_total*fuel_boost_factor_sens;

    specific_boosted = boost_factor_sens*((1 + f_total_boosted)*current.V9 - current.V0);
    thrust_boosted = p.mdot_air*specific_boosted;

    thrust_pi_c_baseline_sweep(i) = current.thrust;
    thrust_pi_c_boost_sweep(i) = thrust_boosted;
end

figure('Color','w');
hold on; grid on; box on;
set(gca,'Color','w','XColor','k','YColor','k','GridColor',[0.8 0.8 0.8]);

title('Thrust Sensitivity vs Compressor Pressure Ratio', ...
    'Color','k','FontWeight','bold','FontSize',14);

xlabel('Compressor Pressure Ratio, \pi_c','Color','k');
ylabel('Thrust, F [N]','Color','k');

plot(pi_c_sweep,thrust_pi_c_baseline_sweep,'-','Color',blue,'LineWidth',2.5);
plot(pi_c_sweep,thrust_pi_c_boost_sweep,'-','Color',red,'LineWidth',2.5);

xline(p.pi_c,'--','Color',red,'LineWidth',1.8);

text(p.pi_c+0.15, min(thrust_pi_c_baseline_sweep)+ ...
    0.15*(max(thrust_pi_c_boost_sweep)-min(thrust_pi_c_baseline_sweep)), ...
    '\pi_c = 4.0', 'Color',red,'FontWeight','bold','FontSize',10);

[~, idx_pi_c] = min(abs(pi_c_sweep - p.pi_c));

plot(p.pi_c,thrust_pi_c_baseline_sweep(idx_pi_c), ...
    'o','MarkerFaceColor','w','MarkerEdgeColor','k','MarkerSize',7);

plot(p.pi_c,thrust_pi_c_boost_sweep(idx_pi_c), ...
    'o','MarkerFaceColor','w','MarkerEdgeColor','k','MarkerSize',7);

formatLegend(legend('Baseline Model','Ramjet-Like Boost Model','Location','best'));

xlim([min(pi_c_sweep) max(pi_c_sweep)]);
ylimWithPadding([thrust_pi_c_baseline_sweep thrust_pi_c_boost_sweep], 0.12);

%% ========================================================================
% EXTRA FIGURE: PERFORMANCE INDEX VS MACH NUMBER
% ========================================================================

performance_index_baseline = specific_thrust_baseline_sweep ./ TSFC_baseline_sweep;
performance_index_boost = specific_thrust_boost_sweep ./ TSFC_boost_sweep;

[PI_max, idx_PI_max] = max(performance_index_boost);
M_PI_max = M_sweep_perf(idx_PI_max);

figure('Color','w');
hold on; grid on; box on;
set(gca,'Color','w','XColor','k','YColor','k','GridColor',[0.8 0.8 0.8]);

title('Estimated Best Operating Mach Number from Performance Index', ...
    'Color','k','FontWeight','bold','FontSize',14);

xlabel('Mach Number, M_0','Color','k');
ylabel('Performance Index, (F/mdot_a)/TSFC','Color','k');

plot(M_sweep_perf,performance_index_baseline,'-','Color',blue,'LineWidth',2.5);
plot(M_sweep_perf,performance_index_boost,'-','Color',red,'LineWidth',2.5);

xline(p.M_start,'--','Color',red,'LineWidth',1.8);

text(p.M_start+0.03, min(performance_index_boost)+ ...
    0.12*(max(performance_index_boost)-min(performance_index_boost)), ...
    'M_0 = 2.2', 'Color',red,'FontWeight','bold','FontSize',10);

plot(M_PI_max,PI_max,'o', ...
    'MarkerFaceColor','w','MarkerEdgeColor','k','MarkerSize',8);

text(M_PI_max-0.35, PI_max+0.04*(max(performance_index_boost)-min(performance_index_boost)), ...
    sprintf('Best M_0 = %.2f',M_PI_max), ...
    'Color','k','FontWeight','bold','FontSize',10);

formatLegend(legend('Baseline Model','Ramjet-Like Boost Model','Location','best'));

xlim([0 3.5]);
ylimWithPadding([performance_index_baseline performance_index_boost], 0.12);

fprintf('\n===== PERFORMANCE INDEX RESULT =====\n');
fprintf('Best boosted performance index occurs near M0 = %.2f\n', M_PI_max);

%% ========================================================================
% LOCAL FUNCTIONS
% ========================================================================

function out = evalCycle(M, pi_c_current, use_afterburner, p)
    % Evaluates the simplified turbojet / afterburning cycle at a given Mach
    % number and compressor pressure ratio.

    gamma = p.gamma;
    cp = p.cp;
    R = p.R;

    % Freestream
    out.M = M;
    out.T0 = p.T0;
    out.P0 = p.P0;

    out.a0 = sqrt(gamma*R*out.T0);
    out.V0 = M*out.a0;

    % Freestream total properties
    out.tau_r = 1 + ((gamma - 1)/2)*M^2;
    out.pi_r = out.tau_r^(gamma/(gamma - 1));

    out.Tt0 = out.T0*out.tau_r;
    out.Pt0 = out.P0*out.pi_r;

    % Inlet / diffuser
    out.Tt2 = out.Tt0;
    out.Pt2 = out.Pt0*p.pi_d;

    % Compressor
    out.tau_c = pi_c_current^((gamma - 1)/gamma);
    out.Tt3 = out.Tt2*out.tau_c;
    out.Pt3 = out.Pt2*pi_c_current;

    % Main combustor
    out.Tt4 = p.Tt4;
    out.Pt4 = out.Pt3*p.pi_b;

    out.f = cp*(out.Tt4 - out.Tt3)/(p.eta_b*p.h_PR - cp*out.Tt4);

    % Turbine
    out.Tt5 = out.Tt4 - (out.Tt3 - out.Tt2)/(1 + out.f);
    out.Pt5 = out.Pt4*(out.Tt5/out.Tt4)^(gamma/(gamma - 1));

    % Afterburner or dry operation
    if use_afterburner
        out.Tt7 = p.Tt7;
        out.Pt7 = out.Pt5*p.pi_ab;

        out.f_AB = ((1 + out.f)*cp*(out.Tt7 - out.Tt5))/(p.eta_ab*p.h_PR - cp*out.Tt7);
        out.f_total = out.f + out.f_AB;
    else
        out.Tt7 = out.Tt5;
        out.Pt7 = out.Pt5;

        out.f_AB = 0;
        out.f_total = out.f;
    end

    % Nozzle
    out.Tt9 = p.tau_n*out.Tt7;
    out.Pt9 = out.Pt7*p.pi_n;

    out.P9 = out.P0;
    out.T9 = out.Tt9*(out.P9/out.Pt9)^((gamma - 1)/gamma);

    out.V9 = sqrt(2*p.eta_n*cp*(out.Tt9 - out.T9));

    % Performance
    out.specific_thrust = (1 + out.f_total)*out.V9 - out.V0;
    out.thrust = p.mdot_air*out.specific_thrust;
    out.TSFC = out.f_total/out.specific_thrust;
end

function [boost_factor, fuel_boost_factor] = smoothBoost(M, p)
    % Smooth ramjet-like boost model after M_start.
    % This is a sensitivity correction, not a full physical J58 inlet model.

    if M < p.M_start
        boost_factor = 1.0;
        fuel_boost_factor = 1.0;
    else
        x = (M - p.M_start)/(p.M_end - p.M_start);
        x = min(max(x,0),1);

        smooth_step = 3*x^2 - 2*x^3;

        boost_factor = 1.0 + p.boost_max*smooth_step;
        fuel_boost_factor = 1.0 + p.fuel_boost_max*smooth_step;
    end
end

function ylimWithPadding(data, padFraction)
    % Applies y-axis limits with padding around the provided data array.

    ymin = min(data(:));
    ymax = max(data(:));

    if ymax == ymin
        ypad = 1;
    else
        ypad = padFraction*(ymax - ymin);
    end

    ylim([ymin - ypad, ymax + ypad]);
end

function formatLegend(lgd)
    % Formats legends for white background and black text.

    lgd.TextColor = 'k';
    lgd.Color = 'w';
    lgd.EdgeColor = 'k';
    lgd.FontSize = 10;
end

function markMachLines(M_start, M0, y_at_M0, ymin, ymax, red)
    % Adds Mach 2.2 and Mach 3.3 markers to Mach sweep plots.

    xline(M_start,'--','Color',red,'LineWidth',1.8);

    text(M_start+0.03, ymin + 0.12*(ymax - ymin), ...
        'M_0 = 2.2', ...
        'Color',red,'FontWeight','bold','FontSize',10);

    plot(M0,y_at_M0,'o', ...
        'MarkerFaceColor','w','MarkerEdgeColor','k','MarkerSize',7);

    text(M0-0.55, y_at_M0 + 0.04*(ymax - ymin), ...
        'M_0 = 3.3', ...
        'Color','k','FontWeight','bold','FontSize',10);
end