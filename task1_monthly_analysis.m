% ================================================================
% task1_monthly_analysis.m
% Industry 4.0 Assignment | B.Tech EE 4th Sem | 2025-26
% Task 1: Monthly Electricity Consumption & Cost Analysis
%
% Consumer Details:
%   Location  : Bhavnagar, Gujarat
%   DISCOM    : PGVCL (Paschim Gujarat Vij Company Limited)
%   Tariff    : LT Domestic | GERC Approved FY 2025-26
%   Year      : Calendar Year 2025 (Jan–Dec)
%
% PGVCL Domestic Slab Rates (GERC 2025-26):
%   Slab 1 :  0 -  50 units → Rs. 3.05/kWh
%   Slab 2 : 51 - 100 units → Rs. 3.50/kWh
%   Slab 3 : 101- 250 units → Rs. 4.15/kWh
%   Slab 4 : 251+    units  → Rs. 5.20/kWh
%   Fixed Charge: ~Rs. 75/month | Electricity Duty: ~6%
% ================================================================
clc; clear; close all;

%% ============================================================
%  SECTION 1: RAW BILL DATA
%  Source: Actual PGVCL household bills — Jan to Dec 2025
%  Note: May 2025 = 43 kWh (House vacant — family vacation)
%        This month is flagged but retained in annual totals.
% ============================================================
months = {'Jan','Feb','Mar','Apr','May','Jun',...
          'Jul','Aug','Sep','Oct','Nov','Dec'};
units  = [183, 197, 263, 317,  43, 423, 377, 348, 302, 257, 218, 193];
cost   = [882, 949, 1279,1596, 256,2220,1949,1779,1508,1244,1050, 930];

%% ============================================================
%  SECTION 2: SLAB-WISE TARIFF VERIFICATION
%  Reconstructing expected bill from PGVCL slab rates
%  to cross-verify against actual bills
% ============================================================
% PGVCL Slab rates
s1_rate = 3.05;  s1_lim = 50;
s2_rate = 3.50;  s2_lim = 100;
s3_rate = 4.15;  s3_lim = 250;
s4_rate = 5.20;
fixed_charge = 75;
ed_rate = 0.06;  % Electricity Duty 6%

calc_cost = zeros(1,12);
for i = 1:12
    u = units(i);
    ec = 0;
    if u <= s1_lim
        ec = u * s1_rate;
    elseif u <= s2_lim
        ec = s1_lim*s1_rate + (u-s1_lim)*s2_rate;
    elseif u <= s3_lim
        ec = s1_lim*s1_rate + (s2_lim-s1_lim)*s2_rate + (u-s2_lim)*s3_rate;
    else
        ec = s1_lim*s1_rate + (s2_lim-s1_lim)*s2_rate + ...
             (s3_lim-s2_lim)*s3_rate + (u-s3_lim)*s4_rate;
    end
    calc_cost(i) = ec*(1+ed_rate) + fixed_charge;
end

%% ============================================================
%  SECTION 3: SUMMARY STATISTICS
% ============================================================
annual_units = sum(units);
annual_cost  = sum(cost);
avg_monthly  = mean(units);
avg_tariff   = annual_cost / annual_units;  % energy-weighted

% Exclude May anomaly for representative average
units_excl_may     = units([1:4, 6:12]);
avg_monthly_normal = mean(units_excl_may);

fprintf('============================================================\n');
fprintf('     ANNUAL ELECTRICITY ANALYSIS — BHAVNAGAR (PGVCL)\n');
fprintf('============================================================\n');
fprintf('Annual Consumption        : %d kWh\n',    annual_units);
fprintf('Annual Cost               : INR %d\n',    annual_cost);
fprintf('Avg Monthly (incl. May)   : %.1f kWh\n',  avg_monthly);
fprintf('Avg Monthly (excl. May*)  : %.1f kWh\n',  avg_monthly_normal);
fprintf('Avg Cost per Unit         : INR %.2f/kWh\n', avg_tariff);
fprintf('\n* May 2025: House vacant (family vacation) — 43 kWh anomaly\n');

[~, imax] = max(units); [~, imin] = min(units);
fprintf('\nPeak Month : %s — %d kWh | INR %d\n', months{imax}, units(imax), cost(imax));
fprintf('Min  Month : %s — %d kWh | INR %d (vacation anomaly)\n', months{imin}, units(imin), cost(imin));

fprintf('\n--- Slab-wise Bill Verification ---\n');
fprintf('%-5s  %8s  %10s  %10s  %8s\n','Month','Actual(₹)','Calc(₹)','Diff(₹)','Status');
fprintf('%s\n', repmat('-',1,50));
for i = 1:12
    diff = cost(i) - calc_cost(i);
    if abs(diff) < 100
        status = 'OK';
    else
        status = 'CHECK';
    end
    fprintf('%-5s  %8d  %10.1f  %10.1f  %8s\n',...
        months{i}, cost(i), calc_cost(i), diff, status);
end

%% ============================================================
%  SECTION 4: SLAB CONTRIBUTION ANALYSIS
%  How much consumption falls in each slab?
% ============================================================
slab_kwh = zeros(1,4);
for i = 1:12
    u = units(i);
    slab_kwh(1) = slab_kwh(1) + min(u, 50);
    slab_kwh(2) = slab_kwh(2) + max(0, min(u,100) - 50);
    slab_kwh(3) = slab_kwh(3) + max(0, min(u,250) - 100);
    slab_kwh(4) = slab_kwh(4) + max(0, u - 250);
end
fprintf('\n--- Annual Slab-wise Consumption Breakdown ---\n');
fprintf('Slab 1 (0-50  units) @₹3.05: %5.0f kWh = ₹%6.0f\n', slab_kwh(1), slab_kwh(1)*s1_rate);
fprintf('Slab 2 (51-100 units) @₹3.50: %5.0f kWh = ₹%6.0f\n', slab_kwh(2), slab_kwh(2)*s2_rate);
fprintf('Slab 3 (101-250 units)@₹4.15: %5.0f kWh = ₹%6.0f\n', slab_kwh(3), slab_kwh(3)*s3_rate);
fprintf('Slab 4 (250+ units)   @₹5.20: %5.0f kWh = ₹%6.0f\n', slab_kwh(4), slab_kwh(4)*s4_rate);

%% ============================================================
%  SECTION 5: DUAL-AXIS VISUALIZATION
% ============================================================
figure('Color','w', 'Position',[50 50 1100 520]);

% --- Bar chart: Consumption ---
yyaxis left
b = bar(1:12, units, 0.6, 'FaceColor','flat', 'EdgeColor','none');
neon_colors = [linspace(1,1,12)', linspace(0.25,0.85,12)', linspace(0.6,0.1,12)'];
for i = 1:12
    b.CData(i,:) = neon_colors(i,:);
end
ylabel('Consumption (kWh)', 'FontWeight','bold', 'FontSize',12);
ylim([0, max(units)*1.30]);

% --- Line chart: Cost ---
yyaxis right
plot(1:12, cost, '-o', 'LineWidth',2.5, 'MarkerSize',7,...
     'Color',[0 0.9 0.4], 'MarkerFaceColor',[0 0.7 0.3]);
ylabel('Bill Amount (INR)', 'FontWeight','bold', 'FontSize',12);
ylim([0, max(cost)*1.30]);

% --- Axes formatting ---
set(gca,'XTick',1:12,'XTickLabel',months,'FontSize',11);
xlabel('Month — Calendar Year 2025', 'FontWeight','bold', 'FontSize',12);
title({'Monthly Electricity: Consumption & Cost';...
       'Bhavnagar Residence | PGVCL | FY 2025'},...
      'FontSize',13, 'FontWeight','bold');
grid on; xlim([0.5,12.5]);
legend('Energy (kWh)','Cost (₹)','Location','northwest','FontSize',10);

% --- Annotate Peak, Min, Vacation ---
yyaxis left
text(imax, units(imax)+22,...
     sprintf('▲ PEAK\n%d kWh', units(imax)),...
     'Color',[0.9 0 0],'FontWeight','bold','FontSize',9,...
     'HorizontalAlignment','center');
text(imin, units(imin)+22,...
     sprintf('▼ VACATION\n%d kWh', units(imin)),...
     'Color',[1 0.5 0],'FontWeight','bold','FontSize',9,...
     'HorizontalAlignment','center');

% Second lowest (actual operational minimum)
units_temp = units; units_temp(imin) = inf;
[~, imin2] = min(units_temp);
text(imin2, units(imin2)+22,...
     sprintf('MIN\n%d kWh', units(imin2)),...
     'Color',[0 0.75 0],'FontWeight','bold','FontSize',9,...
     'HorizontalAlignment','center');

% --- Summary annotation box ---
str = {sprintf('Annual Total : %d kWh', annual_units),...
       sprintf('Annual Cost  : ₹%d', annual_cost),...
       sprintf('Avg Rate     : ₹%.2f/kWh', avg_tariff),...
       sprintf('Avg/Month*   : %.0f kWh', avg_monthly_normal),...
       '* excl. May vacation'};
annotation('textbox',[0.13 0.62 0.19 0.20],...
           'String',str,'FitBoxToText','on',...
           'BackgroundColor','white','EdgeColor',[0.4 0.4 0.4],...
           'FontSize',8.5,'FontWeight','bold');

