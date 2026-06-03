% ================================================================
% task2_load_profile.m
% Industry 4.0 Assignment | B.Tech EE 4th Sem | 2025-26
% Task 2: Daily Load Profile Construction
%
% Location : Bhavnagar, Gujarat (Coastal Saurashtra)
% DISCOM   : PGVCL
%
% Appliance Inventory (Actual Home):
%   Ceiling Fan   : 4 × 75W  = 300W  = 0.30 kW
%   LED Lights    : 6 × 20W  = 120W  = 0.12 kW
%   AC (1.5T)     : 1 × 1500W        = 1.50 kW
%   Refrigerator  : 1 × 150W (cyclic) = 0.15 kW rated
%   TV (LED 42")  : 1 × 80W          = 0.08 kW
%   Miscellaneous : 1 × 100W          = 0.10 kW
%
% NOTE: Geyser and Washing Machine NOT present in this household.
%
% Bhavnagar Coastal Note:
%   Arabian Sea breeze reduces evening temperatures 3-5 deg C
%   vs inland Gujarat. AC usage peaks in afternoon (14-16h),
%   NOT at midnight like Ahmedabad/Rajkot households.
%   This is validated by annual consumption data (June=423 kWh
%   vs inland comparable of 550-650 kWh for same appliances).
%
% Cross-verify target: ~14.1 kWh/day (June 423 kWh / 30 days)
% ================================================================
clc; clear; close all;

hours = 0:23;

%% ============================================================
%  SECTION 1: RATED POWER (kW)
% ============================================================
fan_power    = 0.30;   % 4 fans × 75W
light_power  = 0.12;   % 6 LED lights × 20W
ac_power     = 1.50;   % 1.5T split AC
fridge_power = 0.15;   % 150W rated, cyclic
tv_power     = 0.08;   % LED 42" TV
misc_power   = 0.10;   % Router + chargers + standby

%% ============================================================
%  SECTION 2: HOURLY USAGE PROFILES
%  (0 = off, 1 = full rated power)
%  Bhavnagar summer weekday — sea breeze effect included
% ============================================================

fans   = [0.5 0.5 0.5 0.4 0.4 0.5 0.7 0.8 0.7 0.7 0.7 0.8 ...
          0.8 0.9 1.0 1.0 1.0 1.0 1.0 1.0 1.0 0.9 0.8 0.6];

lights = [0.1 0.1 0.0 0.0 0.0 0.1 0.3 0.3 0.1 0.0 0.0 0.0 ...
          0.0 0.0 0.1 0.2 0.4 0.8 1.0 1.0 1.0 1.0 0.7 0.3];

% WITH THIS (coastal Bhavnagar — 1 active AC, afternoon peak only):
ac = [0.0 0.0 0.0 0.0 0.0 0.0 0.0 0.0 0.0 0.0 0.0 0.1 ...
      0.2 0.4 0.6 0.7 0.6 0.3 0.2 0.3 0.4 0.3 0.1 0.0];


tv     = [0.0 0.0 0.0 0.0 0.0 0.0 0.2 0.5 0.4 0.3 0.3 0.3 ...
          0.3 0.3 0.2 0.1 0.2 0.5 0.9 1.0 1.0 0.8 0.4 0.1];

% Fridge: sinusoidal duty — more cycles in hot afternoon
fridge = 0.38 + 0.06*sin((hours - 3)/24 * 2*pi);

misc   = [0.3 0.3 0.3 0.3 0.3 0.3 0.4 0.5 0.4 0.4 0.4 0.4 ...
          0.4 0.4 0.4 0.5 0.6 0.6 0.7 0.7 0.6 0.5 0.4 0.3];

%% ============================================================
%  SECTION 3: LOAD CALCULATION
% ============================================================
fan_load    = fans   * fan_power;
light_load  = lights * light_power;
ac_load     = ac     * ac_power;
tv_load     = tv     * tv_power;
fridge_load = fridge * fridge_power;
misc_load   = misc   * misc_power;

% Primary variable — used by Task 3 and Task 4
load_kW = fan_load + light_load + ac_load + ...
          tv_load  + fridge_load + misc_load;
load_W  = load_kW * 1000;  % for Task 3 compatibility

%% ============================================================
%  SECTION 4: KEY METRICS + CONSOLE OUTPUT
% ============================================================
daily_kWh   = sum(load_kW);
peak_kW     = max(load_kW);
base_kW     = min(load_kW);
load_factor = mean(load_kW) / peak_kW;
est_monthly = daily_kWh * 30;
[~, peak_hr] = max(load_kW);

appliance_energy = [sum(fan_load), sum(light_load), sum(ac_load), ...
                    sum(tv_load),  sum(fridge_load), sum(misc_load)];
app_names = {'Ceiling Fans','LED Lights','AC (1.5T)',...
             'Television','Refrigerator','Miscellaneous'};

fprintf('============================================================\n');
fprintf('   DAILY LOAD PROFILE — BHAVNAGAR HOUSEHOLD (PGVCL)\n');
fprintf('   Profile: Typical Summer Weekday\n');
fprintf('============================================================\n');
fprintf('Daily Energy         : %.2f kWh\n', daily_kWh);
fprintf('Peak Demand          : %.2f kW  @ %02d:00 hrs\n', peak_kW, peak_hr-1);
fprintf('Base Load            : %.2f kW\n', base_kW);
fprintf('Average Load         : %.2f kW\n', mean(load_kW));
fprintf('Load Factor          : %.2f\n',    load_factor);
fprintf('\n--- Appliance-wise Daily Energy ---\n');
for i = 1:length(app_names)
    fprintf('  %-18s : %.2f kWh  (%.1f%%)\n', ...
        app_names{i}, appliance_energy(i), ...
        appliance_energy(i)/daily_kWh*100);
end
fprintf('  %-18s : %.2f kWh\n','TOTAL', daily_kWh);
fprintf('\n--- Cross-Verification (Task 2f) ---\n');
fprintf('Estimated Monthly    : %.0f kWh  (daily × 30)\n', est_monthly);
fprintf('Actual June Bill     : 423 kWh\n');
fprintf('Deviation            : %.1f%%\n', abs(est_monthly-423)/423*100);
if abs(est_monthly - 423)/423 < 0.15
    fprintf('Status               : PASS (within 15%% tolerance)\n');
else
    fprintf('Status               : REVIEW (exceeds 15%% tolerance)\n');
end
fprintf('============================================================\n');

%% ============================================================
%  SECTION 5: ALL PLOTS IN ONE WINDOW
%  Layout: 2×2 grid
%    [1,1] Stacked area — appliance breakdown
%    [1,2] Total load curve with shading
%    [2,1] Appliance energy bar chart
%    [2,2] Pie chart — daily energy share
% ============================================================

colors = [
    1.0 0.2 0.8;   % pink    — fans
    1.0 0.9 0.2;   % yellow  — lights
    1.0 0.3 0.3;   % red     — AC
    0.7 0.2 1.0;   % purple  — TV
    0.2 1.0 0.4;   % green   — fridge
    1.0 0.6 0.0;   % orange  — misc
];

fig = figure('Color','w', 'Position',[30 30 1300 820]);
sgtitle('Task 2: Daily Load Profile Analysis | Bhavnagar (PGVCL) | Summer Weekday',...
        'FontSize',14,'FontWeight','bold');

% ── PLOT 1 (top-left): Stacked area ──────────────────────────
ax1 = subplot(2,2,1);
h = area(hours, [fan_load' light_load' ac_load' ...
                 tv_load'  fridge_load' misc_load'], ...
         'LineStyle','none');
for i = 1:6
    h(i).FaceColor = colors(i,:);
    h(i).FaceAlpha = 0.88;
end
xlabel('Hour of Day','FontWeight','bold');
ylabel('Load (kW)','FontWeight','bold');
title('Appliance Breakdown (Stacked)','FontWeight','bold');
legend('Fans','Lights','AC','TV','Fridge','Misc',...
       'Location','northwest','FontSize',8);
set(ax1,'XTick',0:4:23); xlim([0 23]); grid on;

% Annotate peak on stacked plot
text(peak_hr-1, peak_kW+0.05, sprintf('Peak\n%.2f kW',peak_kW),...
     'HorizontalAlignment','center','FontWeight','bold',...
     'Color',[0.8 0 0],'FontSize',8);

% ── PLOT 2 (top-right): Total load curve ─────────────────────
ax2 = subplot(2,2,2);
fill([hours fliplr(hours)],[load_kW zeros(size(load_kW))],...
     [1 0.4 0.7],'FaceAlpha',0.25,'EdgeColor','none');
hold on;
plot(hours, load_kW,'LineWidth',2.5,'Color',[0.9 0 0.5]);
plot(peak_hr-1, peak_kW,'p','MarkerSize',14,...
     'MarkerFaceColor',[1 0 0],'MarkerEdgeColor','k');
yline(base_kW,'--g','LineWidth',1.8);

% Stats box
annotation('textbox',...
    [ax2.Position(1)+0.01, ax2.Position(2)+0.04, 0.16, 0.18],...
    'String',{sprintf('Energy : %.2f kWh',daily_kWh),...
              sprintf('Peak   : %.2f kW',peak_kW),...
              sprintf('Base   : %.2f kW',base_kW),...
              sprintf('LF     : %.2f',load_factor),...
              sprintf('~Mthly : %.0f kWh',est_monthly)},...
    'FitBoxToText','on','BackgroundColor','white',...
    'EdgeColor',[0.5 0.5 0.5],'FontSize',8,'FontWeight','bold');

xlabel('Hour of Day','FontWeight','bold');
ylabel('Load (kW)','FontWeight','bold');
title('Total Load Curve + Load Factor','FontWeight','bold');
legend('Energy Area','Total Load','Peak','Base Load',...
       'Location','northeast','FontSize',8);
set(ax2,'XTick',0:4:23); xlim([0 23]); grid on;

% ── PLOT 3 (bottom-left): Appliance energy bar ───────────────
ax3 = subplot(2,2,3);
b = bar(appliance_energy,'FaceColor','flat','EdgeColor','none');
for i = 1:6
    b.CData(i,:) = colors(i,:);
end
set(ax3,'XTickLabel',{'Fans','Lights','AC','TV','Fridge','Misc'},...
        'FontSize',9);
ylabel('Daily Energy (kWh)','FontWeight','bold');
title('Daily Energy per Appliance','FontWeight','bold');
grid on; ylim([0 max(appliance_energy)*1.25]);

% Value labels on bars
for i = 1:6
    text(i, appliance_energy(i)+0.05,...
         sprintf('%.2f\nkWh', appliance_energy(i)),...
         'HorizontalAlignment','center','FontSize',8,'FontWeight','bold');
end

% ── PLOT 4 (bottom-right): Pie chart ─────────────────────────
ax4 = subplot(2,2,4);
explode = appliance_energy == max(appliance_energy);

%  FIXED percentage calculation (no double scaling)
percent_vals = appliance_energy / daily_kWh;

pie_labels = cellfun(@(n,p) sprintf('%s\n%.1f%%', n, p*100), ...
             app_names, num2cell(percent_vals), ...
             'UniformOutput',false);

p = pie(appliance_energy, explode, pie_labels);

% Apply colors to pie slices
pie_patch_idx = 1;
for i = 1:length(p)
    if strcmp(get(p(i),'Type'),'patch')
        p(i).FaceColor = colors(pie_patch_idx,:);
        pie_patch_idx = pie_patch_idx + 1;
        if pie_patch_idx > size(colors,1)
            break;
        end
    end
end