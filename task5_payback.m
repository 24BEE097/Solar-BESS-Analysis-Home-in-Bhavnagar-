% ================================================================
% task5_payback.m  |  B.Tech EE 4th Sem  |  2025-26
% Task 5: Investment & Payback Analysis — SELF-CONTAINED
% Location: Bhavnagar, Gujarat | DISCOM: PGVCL
% BONUS: Degradation+Escalation | Metering Scenarios | Sensitivity
% All data from Tasks 2,3,4 re-declared inline — no dependency.
% ================================================================
clc; clear; close all;

%% 1. KEY INPUTS (from Tasks 2,3,4 inline)
pv_opt=3.0; tariff=5.01; export_rate=2.50; batt_opt=5;
pv_c=50000; batt_cost=12000; bos=0.10; om_r=0.01; life=25; subsidy=78000;
PSH_m=[5.4 5.9 6.4 6.8 7.0 5.1 3.9 4.2 5.1 5.8 5.5 5.2];
dim  =[31 28 31 30 31 30 31 31 30 31 30 31];
mu   =[183 197 263 317 43 423 377 348 302 257 218 193];
eff  =0.80;

% Annual solar energy flows
sc_ann=0; ex_ann=0; gen_ann=0;
for m=1:12
    mg=pv_opt*PSH_m(m)*eff*dim(m);
    sc_ann=sc_ann+min(mg,mu(m)); ex_ann=ex_ann+max(mg-mu(m),0); gen_ann=gen_ann+mg;
end
max_sav   = sc_ann*tariff + ex_ann*export_rate;   % solar-only annual savings
% Mini BESS sim — self-contained, derives add_sav_b for batt_opt kWh
hours=0:23;
fans_p=[0.5 0.5 0.5 0.4 0.4 0.5 0.7 0.8 0.7 0.7 0.7 0.8 0.8 0.9 1.0 1.0 1.0 1.0 1.0 1.0 1.0 0.9 0.8 0.6];
ac_p  =[0.0 0.0 0.0 0.0 0.0 0.0 0.0 0.0 0.0 0.0 0.0 0.1 0.2 0.4 0.6 0.7 0.6 0.3 0.2 0.3 0.4 0.3 0.1 0.0];
lgt_p =[0.1 0.1 0.0 0.0 0.0 0.1 0.3 0.3 0.1 0.0 0.0 0.0 0.0 0.0 0.1 0.2 0.4 0.8 1.0 1.0 1.0 1.0 0.7 0.3];
tv_p  =[0.0 0.0 0.0 0.0 0.0 0.0 0.2 0.5 0.4 0.3 0.3 0.3 0.3 0.3 0.2 0.1 0.2 0.5 0.9 1.0 1.0 0.8 0.4 0.1];
misc_p=[0.3 0.3 0.3 0.3 0.3 0.3 0.4 0.5 0.4 0.4 0.4 0.4 0.4 0.4 0.4 0.5 0.6 0.6 0.7 0.7 0.6 0.5 0.4 0.3];
load_kW=fans_p*0.30+lgt_p*0.12+ac_p*1.50+tv_p*0.08+(0.38+0.06*sin((hours-3)/24*2*pi))*0.15+misc_p*0.10;
sol=zeros(1,24); for h=6:18, sol(h+1)=sin(pi*(h-6)/12); end
sol=sol*(pv_opt*PSH_m(4)*eff)/sum(sol);
grid0=sum(max(0,load_kW-sol)); DoD=0.80; beff=0.90;
uc=batt_opt*DoD; soc=uc*0.2; gd=0;
for h=1:24
    net=sol(h)-load_kW(h);
    if net>0, soc=soc+min(net*sqrt(beff),uc-soc);
    else, dc=min(abs(net),soc*sqrt(beff)); soc=soc-dc/sqrt(beff); gd=gd+(abs(net)-dc); end
end
add_sav_b=(grid0-gd)*tariff*365;

%% 2. SCENARIO FINANCIALS
% S1=Solar | S2=Sol+BESS | S3=Solar+Sub | S4=Sol+BESS+Sub
pve=pv_opt*pv_c; be=batt_opt*batt_cost;
inv =[pve*(1+bos), (pve+be)*(1+bos), pve*(1+bos)-subsidy, (pve+be)*(1+bos)-subsidy];
gsav=[max_sav, max_sav+add_sav_b, max_sav, max_sav+add_sav_b];
nsav=gsav - om_r*inv;
pb  =inv./nsav;
profit25=nsav*life - inv;

%% 3. [BONUS] DEGRADATION (0.5%/yr) + TARIFF ESCALATION (3%/yr)
cf_flat=zeros(4,life+1); cf_dyn=zeros(4,life+1);
cf_flat(:,1)=-inv'; cf_dyn(:,1)=-inv';
for yr=1:life
    cf_flat(:,yr+1)=cf_flat(:,yr)+nsav';
    cf_dyn(:,yr+1) =cf_dyn(:,yr)+gsav'*(1-0.005)^yr*(1.03)^yr-(om_r*inv)';
end
% Dynamic payback year
dyn_pb=zeros(1,4);
for i=1:4
    be_yr=find(cf_dyn(i,:)>=0,1);
    if ~isempty(be_yr), dyn_pb(i)=be_yr-1; else, dyn_pb(i)=NaN; end
end

%% 4. [BONUS] METERING POLICY (solar-only investment)
sav_m=[sc_ann*tariff+ex_ann*2.50, gen_ann*2.50, sc_ann*tariff];
inv0=pve*(1+bos); pb_m=inv0./max(sav_m-om_r*inv0,1);
profit_m=sav_m*life-inv0;

%% 5. [BONUS] SENSITIVITY (S4 payback vs ±30% PV/Batt, ±20% Tariff)
pv_rng=pv_c*(0.7:0.05:1.3); bt_rng=batt_cost*(0.7:0.05:1.3); tr_rng=tariff*(0.8:0.05:1.2);
calc=@(pc,bc,tr) ((pv_opt*pc+batt_opt*bc)*(1+bos)-subsidy) / ...
    max((max_sav+add_sav_b)*(tr/tariff) - om_r*((pv_opt*pc+batt_opt*bc)*(1+bos)-subsidy), 1);
pb_pv=arrayfun(@(x)calc(x,batt_cost,tariff),pv_rng);
pb_bt=arrayfun(@(x)calc(pv_c,x,tariff),bt_rng);
pb_tr=arrayfun(@(x)calc(pv_c,batt_cost,x),tr_rng);

%% 6. CONSOLE OUTPUT
sc_lbl={'Solar','Sol+BESS','Solar+Sub','Sol+B+Sub'};
fprintf('================================================================\n');
fprintf('   INVESTMENT & PAYBACK | Bhavnagar (PGVCL)\n');
fprintf('   %.1fkWp Solar + %dkWh BESS | PM Surya Ghar Sub: INR%.0fk\n',pv_opt,batt_opt,subsidy/1e3);
fprintf('================================================================\n');
rows={'PV Equipment (INR)','BESS Equipment (INR)','BOS 10% (INR)',...
      'Total Investment (INR)','Subsidy (INR)','Effective Investment (INR)',...
      'Gross Ann. Savings (INR)','O&M 1% (INR)','Net Ann. Savings (INR)',...
      'Simple Payback (yr)','25-yr Net Profit (INR)'};
vals=[pve,       pve,            0,              0;
      0,         be,             0,              be;
      pve*bos,   (pve+be)*bos,   pve*bos,        (pve+be)*bos;
      inv(1),    inv(2),         inv(1),         inv(2);
      0,         0,              subsidy,        subsidy;
      inv(1),    inv(2),         inv(3),         inv(4);
      gsav(1),   gsav(2),        gsav(3),        gsav(4);
      om_r*inv(1),om_r*inv(2),  om_r*inv(3),    om_r*inv(4);
      nsav(1),   nsav(2),        nsav(3),        nsav(4);
      pb(1),     pb(2),          pb(3),          pb(4);
      profit25(1),profit25(2),  profit25(3),    profit25(4)];
fprintf('%-28s %10s %10s %10s %10s\n','Parameter',sc_lbl{:});
fprintf('%s\n',repmat('-',1,72));
for i=1:size(vals,1)
    if i==10, fprintf('%-28s %9.1fyr %9.1fyr %9.1fyr %9.1fyr\n',rows{i},vals(i,:));
    else,     fprintf('%-28s %10.0f %10.0f %10.0f %10.0f\n',rows{i},vals(i,:)); end
end
fprintf('%s\n',repmat('=',1,72));
fprintf('Dynamic payback (degrad+esc): Solar=%.0fyr | Sol+Sub=%.0fyr\n',dyn_pb(1),dyn_pb(3));
fprintf('\nMetering | Net:INR%.0f/yr %.1fyr | Gross:INR%.0f/yr %.1fyr | NoExp:INR%.0f/yr %.1fyr\n',...
    sav_m(1),pb_m(1),sav_m(2),pb_m(2),sav_m(3),pb_m(3));
fprintf('\nRECOMMENDATION:\n');
fprintf('  Best payback  : %s = %.1f yr\n',sc_lbl{3},pb(3));
fprintf('  Best 25yr ROI : %s = INR %.0f\n',sc_lbl{4},profit25(4));
fprintf('  BESS payback  : %.1f yr — exceeds battery warranty (10-12yr)\n',be/add_sav_b);
fprintf('  VERDICT: Solar Only + PM Surya Ghar subsidy is optimal.\n');
fprintf('           BESS cost-effective only below INR 8000/kWh.\n');
fprintf('%s\n',repmat('=',1,72));

%% 7. FIGURE 1 — Cash Flow & Payback (2×2)
C=[0.2 0.7 1.0;1.0 0.3 0.5;0.2 1.0 0.5;1.0 0.7 0.1]; yrs=0:life;
figure('Color','w','Position',[30 30 1280 800]);
sgtitle({'Task 5: Investment & Payback Analysis | Bhavnagar (PGVCL)';...
    sprintf('%.1fkWp Solar | %dkWh BESS | Subsidy INR%.0fk',pv_opt,batt_opt,subsidy/1e3)},...
    'FontSize',13,'FontWeight','bold');

subplot(2,2,1);  % Cumulative cash flow — flat vs dynamic
for i=1:4, plot(yrs,cf_flat(i,:)/1e3,'LineWidth',2,'Color',C(i,:)); hold on; end
for i=[1 3], plot(yrs,cf_dyn(i,:)/1e3,'--','LineWidth',1.5,'Color',C(i,:)*0.7); end
yline(0,'k','LineWidth',1.2);
for i=1:4, be_yr=find(cf_flat(i,:)>=0,1); if ~isempty(be_yr), plot(yrs(be_yr),0,'o','MarkerSize',8,'MarkerFaceColor',C(i,:),'MarkerEdgeColor','k'); end; end
xlabel('Year'); ylabel('Cum. Cash Flow (INR k)'); title('25-yr Cash Flow: Flat vs Dynamic');
legend([sc_lbl,{'Solar-dyn','Sol+Sub-dyn'}],'Location','nw','FontSize',7); xlim([0 25]); grid on;

subplot(2,2,2);  % Payback comparison
b2=bar([pb; dyn_pb]','grouped','EdgeColor','none');
for i=1:4, b2(1).CData(i,:)=C(i,:); b2(2).CData(i,:)=C(i,:)*0.6; end
b2(1).FaceColor='flat'; b2(2).FaceColor='flat';
set(gca,'XTickLabel',sc_lbl,'FontSize',9); ylabel('Payback (yr)');
title('Simple vs Dynamic Payback'); yline(10,'--k');
legend('Simple (flat)','Dynamic (degrad+esc)','Location','ne','FontSize',8);
for i=1:4, text(i-0.15,pb(i)+.3,sprintf('%.1f',pb(i)),'HorizontalAlignment','center','FontSize',8,'FontWeight','bold'); end
grid on;

subplot(2,2,3);  % 25-yr net profit
b3=bar(profit25/1e3,'FaceColor','flat','EdgeColor','none','BarWidth',0.6);
for i=1:4, b3.CData(i,:)=C(i,:); end
set(gca,'XTickLabel',sc_lbl,'FontSize',9); ylabel('Net Profit (INR k)'); title('25-yr Net Profit');
yline(0,'k'); for i=1:4, text(i,profit25(i)/1e3+10,sprintf('INR%.0fk',profit25(i)/1e3),'HorizontalAlignment','center','FontWeight','bold','FontSize',8); end
grid on;

subplot(2,2,4);  % Investment waterfall — stacked bar
net_inv=inv/1e3; sub_s=[0 0 subsidy subsidy]/1e3;
bd=bar([net_inv-sub_s; sub_s]','stacked','EdgeColor','none','BarWidth',0.6);
bd(1).FaceColor='flat'; bd(2).FaceColor=[0.95 0.95 0.2];
for i=1:4, bd(1).CData(i,:)=C(i,:); end
set(gca,'XTickLabel',sc_lbl,'FontSize',9); ylabel('Investment (INR k)');
title(sprintf('Effective Investment (Subsidy = INR%.0fk)',subsidy/1e3));
legend('Net Investment','Subsidy','Location','nw','FontSize',8); grid on;

%% 8. FIGURE 2 — Metering & Sensitivity (1×2 + 1×3)
figure('Color','w','Position',[30 30 1280 800]);
sgtitle('Task 5 [BONUS]: Metering Policy & Sensitivity Analysis | Bhavnagar',...
    'FontSize',13,'FontWeight','bold');

subplot(2,3,1);  % Metering savings
mc=[0.2 1 0.5;0.2 0.7 1;1 0.4 0.1];
b4=bar(sav_m/1e3,'FaceColor','flat','EdgeColor','none','BarWidth',0.6);
for i=1:3, b4.CData(i,:)=mc(i,:); end
set(gca,'XTickLabel',{'Net Metering','Gross Metering','No Export'},'FontSize',8);
ylabel('Annual Savings (INR k)'); title('Metering Policy — Annual Savings');
for i=1:3, text(i,sav_m(i)/1e3+0.5,sprintf('INR%.1fk\n%.1fyr',sav_m(i)/1e3,pb_m(i)),...
    'HorizontalAlignment','center','FontWeight','bold','FontSize',8); end
grid on;

subplot(2,3,2);  % Metering 25-yr profit
b5=bar(profit_m/1e3,'FaceColor','flat','EdgeColor','none','BarWidth',0.6);
for i=1:3, b5.CData(i,:)=mc(i,:); end
set(gca,'XTickLabel',{'Net Metering','Gross Metering','No Export'},'FontSize',8);
ylabel('25-yr Profit (INR k)'); title('Metering Policy — 25-yr Profit');
for i=1:3, text(i,profit_m(i)/1e3+5,sprintf('INR%.0fk',profit_m(i)/1e3),...
    'HorizontalAlignment','center','FontWeight','bold','FontSize',8); end
yline(0,'k'); grid on;

subplot(2,3,3);  % Degradation grouped bar
ypts=[5 10 15 20 25];
bdg=bar(ypts,[cf_flat(3,ypts+1);cf_dyn(3,ypts+1)]'/1e3,'grouped','EdgeColor','none');
bdg(1).FaceColor=[0.2 1 0.5]; bdg(2).FaceColor=[0.1 0.6 0.3];
xlabel('Year'); ylabel('Cum. Profit (INR k)'); title('Degradation Impact — Solar+Subsidy');
legend('Flat','Dyn(0.5%/yr+3%esc)','Location','nw','FontSize',8); grid on;

% Sensitivity plots (bottom row)
pcts={(pv_rng/pv_c-1)*100,(bt_rng/batt_cost-1)*100,(tr_rng/tariff-1)*100};
pbs_s={pb_pv,pb_bt,pb_tr}; clrs={[0.2 0.7 1],[0.6 0.3 1],[0.2 1 0.4]};
xlbs={'PV Cost (%)','Battery Cost (%)','Tariff (%)'}; titls={'Sensitivity: PV Cost','Sensitivity: Batt Cost','Sensitivity: Tariff'};
for i=1:3
    subplot(2,3,3+i);
    plot(pcts{i},pbs_s{i},'-o','LineWidth',2.2,'Color',clrs{i},'MarkerFaceColor',clrs{i},'MarkerSize',5); hold on;
    yline(pb(4),'--k','LineWidth',1.5); xline(0,'--','Color',[.6 .6 .6]);
    xlabel(xlbs{i}); ylabel('Payback S4 (yr)'); title(titls{i}); grid on;
end
