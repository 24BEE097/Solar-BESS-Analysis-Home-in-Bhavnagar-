% ================================================================
% task3_solar_sizing.m  |  B.Tech EE 4th Sem  |  2025-26
% Task 3: Rooftop Solar PV Sizing — SELF-CONTAINED
% Consumer: Brijrajsinh Chudasama | Roll: 24BEE097
% Location: Bhavnagar, Gujarat (21.76N 72.15E) | DISCOM: PGVCL
% Assumptions: 540Wp mono panel | 80% derating | INR 5.01/kWh tariff
%              Export: INR 2.50/kWh (PGVCL APPC) | INR 50k/kWp cost
% BONUS [+1]: Net-metering vs Gross-metering vs No-Export comparison
% ================================================================
clc; clear; close all;

%% 1. LOAD PROFILE (Bhavnagar summer weekday — Task 2 inline)
hours = 0:23;
fans_u =[0.5 0.5 0.5 0.4 0.4 0.5 0.7 0.8 0.7 0.7 0.7 0.8 0.8 0.9 1.0 1.0 1.0 1.0 1.0 1.0 1.0 0.9 0.8 0.6];
lgt_u  =[0.1 0.1 0.0 0.0 0.0 0.1 0.3 0.3 0.1 0.0 0.0 0.0 0.0 0.0 0.1 0.2 0.4 0.8 1.0 1.0 1.0 1.0 0.7 0.3];
ac_u   =[0.0 0.0 0.0 0.0 0.0 0.0 0.0 0.0 0.0 0.0 0.0 0.1 0.2 0.4 0.6 0.7 0.6 0.3 0.2 0.3 0.4 0.3 0.1 0.0];
tv_u   =[0.0 0.0 0.0 0.0 0.0 0.0 0.2 0.5 0.4 0.3 0.3 0.3 0.3 0.3 0.2 0.1 0.2 0.5 0.9 1.0 1.0 0.8 0.4 0.1];
pump_u =[0.0 0.0 0.0 0.0 0.0 0.0 0.5 1.0 1.0 0.0 0.0 0.0 0.0 0.0 0.0 0.0 0.0 0.0 0.5 1.0 0.0 0.0 0.0 0.0];
misc_u =[0.3 0.3 0.3 0.3 0.3 0.3 0.4 0.5 0.4 0.4 0.4 0.4 0.4 0.4 0.4 0.5 0.6 0.6 0.7 0.7 0.6 0.5 0.4 0.3];
load_kW= fans_u*0.45 + lgt_u*0.12 + ac_u*1.50 + tv_u*0.08 ...
       + (0.38+0.06*sin((hours-3)/24*2*pi))*0.15 + pump_u*0.75 + misc_u*0.10;

%% 2. SOLAR RESOURCE & SYSTEM PARAMS
PSH = [5.4 5.9 6.4 6.8 7.0 5.1 3.9 4.2 5.1 5.8 5.5 5.2];  % Global Solar Atlas
dim = [31 28 31 30 31 30 31 31 30 31 30 31];
mu  = [183 197 263 317 43 423 377 348 302 257 218 193];      % actual monthly bills
eff=0.80; tariff=5.01; export_rate=2.50; cost_kWp=50000;
mlbl={'Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'};

%% 3. PV SWEEP — 1 to 10 kWp in 0.5 steps
sizes=1:0.5:10; n=length(sizes);
gen=zeros(1,n); sc=zeros(1,n); ex=zeros(1,n); gi=zeros(1,n);
for s=1:n
    for m=1:12
        mg=sizes(s)*PSH(m)*eff*dim(m);
        sc(s)=sc(s)+min(mg,mu(m)); ex(s)=ex(s)+max(mg-mu(m),0);
        gi(s)=gi(s)+max(mu(m)-mg,0); gen(s)=gen(s)+mg;
    end
end
sav_nm = sc*tariff + ex*export_rate;   % net metering
sav_gm = gen*export_rate;             % gross metering
sav_ne = sc*tariff;                   % no export

%% 4. OPTIMAL SIZE (diminishing self-consumption returns)
si = find(diff(sc)>50,1,'last')+1; if isempty(si), si=1; end
pv_opt=sizes(si); max_sav=sav_nm(si);
marg_sav=diff(sav_nm)./diff(sizes); marg_cost=cost_kWp*0.5;

%% 5. HOURLY SOLAR PROFILE — April (peak PSH=6.8)
sol=zeros(1,24); for h=6:18, sol(h+1)=sin(pi*(h-6)/12); end
sol=sol*(pv_opt*PSH(4)*eff)/sum(sol);

%% 6. MONTHLY GENERATION vs CONSUMPTION at optimal size
mg_opt=pv_opt*PSH.*eff.*dim;
exp_m=max(mg_opt-mu,0); def_m=max(mu-mg_opt,0);

%% 7. CONSOLE OUTPUT
fprintf('==== SOLAR PV SIZING | Bhavnagar PGVCL | 24BEE097 ====\n');
fprintf('Optimal Size   : %.1f kWp | Ann.Savings: INR %.0f/yr\n',pv_opt,max_sav);
fprintf('Annual Gen     : %.0f kWh | Self-use: %.0f kWh (%.1f%%)\n',...
    gen(si),sc(si),sc(si)/gen(si)*100);
fprintf('Export         : %.0f kWh | Grid import: %.0f kWh\n\n',ex(si),gi(si));
fprintf('%-10s %-12s %-12s %-12s %-12s\n','Size(kWp)','Gen(kWh)','Self(kWh)','Export(kWh)','Sav(INR)');
fprintf('%s\n',repmat('-',1,58));
for s=1:n
    tag=''; if sizes(s)==pv_opt, tag=' << OPT'; end
    fprintf('%-10.1f %-12.0f %-12.0f %-12.0f %-12.0f%s\n',sizes(s),gen(s),sc(s),ex(s),sav_nm(s),tag);
end
fprintf('\n[BONUS] Policy @ %.1f kWp: Net=INR%.0f | Gross=INR%.0f | NoExp=INR%.0f\n',...
    pv_opt,sav_nm(si),sav_gm(si),sav_ne(si));

%% 8. FIGURE 1 — Sizing Analysis (2×2)
Cs=[0.0 0.78 1.0]; Cl=[1.0 0.25 0.55]; Cg=[0.15 1.0 0.35];
Ce=[1.0 0.70 0.10]; Cm=[1.0 0.40 0.10];
figure('Color','w','Position',[40 60 1280 760]);
sgtitle({sprintf('Task 3: Solar PV Sizing | Bhavnagar (PGVCL) | Optimal: %.1f kWp',pv_opt);...
    'Export: INR 2.50/kWh (APPC) | Derating: 80% | 540Wp mono'},'FontSize',12,'FontWeight','bold');

subplot(2,2,1);  % Savings curve
plot(sizes,sav_nm/1e3,'-o','LineWidth',2.2,'Color',Cs,'MarkerFaceColor',Cs,'MarkerSize',5); hold on;
plot(pv_opt,max_sav/1e3,'p','MarkerSize',16,'MarkerFaceColor',[1 0.15 0.15],'MarkerEdgeColor','k');
text(pv_opt+.2,max_sav/1e3,sprintf('  Optimal\n  %.1fkWp\n  INR%.0fk/yr',pv_opt,max_sav/1e3),...
    'FontSize',8,'FontWeight','bold','Color',[.85 .05 .05]);
xline(pv_opt,'--r','LineWidth',1.2,'Alpha',0.6);
xlabel('PV Size (kWp)'); ylabel('Annual Savings (INR k)'); title('Annual Savings vs System Size');
legend('Savings','Optimal','Location','se','FontSize',8); grid on; xlim([1 10]);

subplot(2,2,2);  % Load vs solar
fill([hours fliplr(hours)],[load_kW zeros(1,24)],Cl,'FaceAlpha',.18,'EdgeColor','none'); hold on;
fill([hours fliplr(hours)],[sol zeros(1,24)],Cg,'FaceAlpha',.18,'EdgeColor','none');
fill([hours fliplr(hours)],[min(load_kW,sol) zeros(1,24)],[1 .95 0],'FaceAlpha',.45,'EdgeColor','none');
plot(hours,load_kW,'-','LineWidth',2.3,'Color',Cl);
plot(hours,sol,'-','LineWidth',2.3,'Color',Cg);
xlabel('Hour'); ylabel('Power (kW)');
title(sprintf('Load vs Solar — %.1fkWp | April (PSH=%.1f)',pv_opt,PSH(4)));
legend('Load area','Solar area','Self-use','Load','Solar','Location','nw','FontSize',8);
set(gca,'XTick',0:3:23); xlim([0 23]); grid on;

subplot(2,2,3);  % Stacked self-use vs export
b=bar(sizes,[sc' ex']/1e3,'stacked','EdgeColor','none','BarWidth',0.7);
b(1).FaceColor=Cs; b(2).FaceColor=Ce; hold on;
xline(pv_opt,'--r','LineWidth',1.8);
text(pv_opt+.15,max(sc+ex)/1e3*.9,sprintf(' Opt\n %.1fkWp',pv_opt),'FontSize',8,'Color',[.85 0 0],'FontWeight','bold');
xlabel('PV Size (kWp)'); ylabel('Annual Energy (MWh)'); title('Self-Consumption vs Export');
legend({'Self-use (INR5.01/kWh)','Export (INR2.50/kWh)'},'Location','nw','FontSize',8); grid on;

subplot(2,2,4);  % Marginal savings vs cost
plot(sizes(1:end-1)+.25,marg_sav,'-s','LineWidth',2.2,'Color',Cm,'MarkerFaceColor',Cm,'MarkerSize',6); hold on;
yline(marg_cost,'--k','LineWidth',1.8); xline(pv_opt,'--r','LineWidth',1.3,'Alpha',0.7);
ci=find(marg_sav<marg_cost,1);
if ~isempty(ci), text(sizes(ci)+.1,marg_cost*1.08,sprintf(' Cross\n %.1fkWp',sizes(ci)),'FontSize',8,'Color',[.85 0 0],'FontWeight','bold'); end
xlabel('PV Size (kWp)'); ylabel('Marginal Value (INR/yr)'); title('Marginal Savings vs Cost');
legend('Marginal Savings',sprintf('Marg. Cost INR%.0f',marg_cost),'Location','ne','FontSize',8); grid on; xlim([1 10]);

%% 9. FIGURE 2 — Policy Comparison + Monthly Balance (1×2)
Cnm=[0.1 0.75 1.0]; Cgm=[1.0 0.6 0.1]; Cne=[1.0 0.2 0.4];
figure('Color','w','Position',[60 40 1280 500]);
sgtitle({'Task 3 [BONUS]: Export Policy Comparison + Monthly Energy Balance | Bhavnagar';...
    sprintf('%.1f kWp | Net Metering: INR%.2f/kWh (PGVCL APPC)',pv_opt,export_rate)},'FontSize',12,'FontWeight','bold');

subplot(1,2,1);  % Policy comparison
plot(sizes,sav_nm/1e3,'-o','LineWidth',2.3,'Color',Cnm,'MarkerFaceColor',Cnm,'MarkerSize',5); hold on;
plot(sizes,sav_gm/1e3,'-s','LineWidth',2.3,'Color',Cgm,'MarkerFaceColor',Cgm,'MarkerSize',5);
plot(sizes,sav_ne/1e3,'-^','LineWidth',2.3,'Color',Cne,'MarkerFaceColor',Cne,'MarkerSize',5);
xline(pv_opt,'--r','LineWidth',1.5,'Alpha',0.65);
yoff=max(sav_nm/1e3)*0.04;
for i=1:3
    vals=[sav_nm(si) sav_gm(si) sav_ne(si)]/1e3; clrs={Cnm,Cgm,Cne};
    text(pv_opt,vals(i)+yoff,sprintf(' INR%.1fk',vals(i)),'FontSize',8,'FontWeight','bold','Color',clrs{i});
end
xlabel('PV Size (kWp)'); ylabel('Annual Savings (INR k)'); title('[BONUS] Metering Policy Comparison');
legend({'Net Metering (INR2.50 APPC)','Gross Metering (all gen@APPC)','No Export (self-use only)'},...
    'Location','nw','FontSize',8.5); grid on; xlim([1 10]);

subplot(1,2,2);  % Monthly balance
bw=0.28; x=1:12;
bar(x-bw,mu,bw*2,'FaceColor',[0.2 0.55 1],'EdgeColor','none','DisplayName','Consumption'); hold on;
bar(x+bw,mg_opt,bw*2,'FaceColor',[0.9 0.85 0.1],'EdgeColor','none','DisplayName',sprintf('Solar %.1fkWp',pv_opt));
for m=1:12
    if exp_m(m)>5, text(m+bw,mg_opt(m)+9,sprintf('+%.0f',exp_m(m)),'FontSize',7,'Color',[0 .55 0],'HorizontalAlignment','center','FontWeight','bold'); end
    if def_m(m)>5, text(m-bw,mu(m)+9,sprintf('-%.0f',def_m(m)),'FontSize',7,'Color',[.85 0 0],'HorizontalAlignment','center','FontWeight','bold'); end
end
set(gca,'XTick',1:12,'XTickLabel',mlbl,'FontSize',9);
xlabel('Month'); ylabel('Energy (kWh/month)'); title(sprintf('Monthly Gen vs Consumption — %.1fkWp',pv_opt));
legend('Location','nw','FontSize',8.5); grid on;
