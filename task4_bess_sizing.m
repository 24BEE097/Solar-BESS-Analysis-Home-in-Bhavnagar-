% ================================================================
% task4_bess_sizing.m  |  B.Tech EE 4th Sem  |  2025-26
% Task 4: BESS Sizing — SELF-CONTAINED (no Task 2/3 dependency)
% Location: Bhavnagar, Gujarat | DISCOM: PGVCL
% BONUS: Degradation+Escalation | Metering Policies | Sensitivity
% ================================================================
clc; clear; close all;

%% 1. LOAD PROFILE (Task 2 data inline)
hours = 0:23;
load_kW = [0.5 0.5 0.5 0.4 0.4 0.5 0.7 0.8 0.7 0.7 0.7 0.8 ...
           0.8 0.9 1.0 1.0 1.0 1.0 1.0 1.0 1.0 0.9 0.8 0.6]*0.30 + ...
          [0.1 0.1 0.0 0.0 0.0 0.1 0.3 0.3 0.1 0.0 0.0 0.0 ...
           0.0 0.0 0.1 0.2 0.4 0.8 1.0 1.0 1.0 1.0 0.7 0.3]*0.12 + ...
          [0.0 0.0 0.0 0.0 0.0 0.0 0.0 0.0 0.0 0.0 0.0 0.1 ...
           0.2 0.4 0.6 0.7 0.6 0.3 0.2 0.3 0.4 0.3 0.1 0.0]*1.50 + ...
          [0.0 0.0 0.0 0.0 0.0 0.0 0.2 0.5 0.4 0.3 0.3 0.3 ...
           0.3 0.3 0.2 0.1 0.2 0.5 0.9 1.0 1.0 0.8 0.4 0.1]*0.08 + ...
          (0.38+0.06*sin((hours-3)/24*2*pi))*0.15 + ...
          [0.3 0.3 0.3 0.3 0.3 0.3 0.4 0.5 0.4 0.4 0.4 0.4 ...
           0.4 0.4 0.4 0.5 0.6 0.6 0.7 0.7 0.6 0.5 0.4 0.3]*0.10;

%% 2. SOLAR PROFILE (Task 3 data inline)
% 3.0 kWp optimal | April PSH=6.8 | 80% derating
pv_opt=3.0; eff=0.80; tariff=5.01; export_rate=2.50;
PSH_m=[5.4 5.9 6.4 6.8 7.0 5.1 3.9 4.2 5.1 5.8 5.5 5.2];
dim  =[31 28 31 30 31 30 31 31 30 31 30 31];
mu   =[183 197 263 317 43 423 377 348 302 257 218 193];
solar_hour=zeros(1,24);
for h=6:18, solar_hour(h+1)=sin(pi*(h-6)/12); end
solar_hour=solar_hour*(pv_opt*PSH_m(4)*eff)/sum(solar_hour);

sc_ann=0; ex_ann=0; gen_ann=0;
for m=1:12
    mg=pv_opt*PSH_m(m)*eff*dim(m);
    sc_ann=sc_ann+min(mg,mu(m)); ex_ann=ex_ann+max(mg-mu(m),0); gen_ann=gen_ann+mg;
end
max_sav=sc_ann*tariff+ex_ann*export_rate;

%% 3. BESS SWEEP (1–15 kWh)
DoD=0.80; batt_eff=0.90; batt_cost=12000; batt_sizes=1:15; nb=15;
grid0=sum(max(0,load_kW-solar_hour));
grid_b=zeros(1,nb); add_sav=zeros(1,nb); soc_all=zeros(nb,24);
for b=1:nb
    uc=batt_sizes(b)*DoD; soc=uc*0.2; gd=0;
    for h=1:24
        net=solar_hour(h)-load_kW(h);
        if net>0, soc=soc+min(net*sqrt(batt_eff),uc-soc);
        else, dc=min(abs(net),soc*sqrt(batt_eff)); soc=soc-dc/sqrt(batt_eff); gd=gd+(abs(net)-dc); end
        soc_all(b,h)=soc;
    end
    grid_b(b)=gd; add_sav(b)=(grid0-gd)*tariff*365;
end
[~,ib]=max(add_sav); batt_opt=batt_sizes(ib);
marg_gain=[add_sav(1) diff(add_sav)];

%% 4. INVESTMENT & PAYBACK (4 scenarios)
pv_c=50000; bos=0.10; om_r=0.01; life=25; subsidy=78000;
pve=pv_opt*pv_c; be=batt_opt*batt_cost;
inv =[pve*(1+bos), (pve+be)*(1+bos), pve*(1+bos)-subsidy, (pve+be)*(1+bos)-subsidy];
gsav=[max_sav, max_sav+add_sav(ib), max_sav, max_sav+add_sav(ib)];
nsav=gsav-om_r*inv; pb=inv./nsav;

%% 5. [BONUS] DEGRADATION (0.5%/yr) + TARIFF ESCALATION (3%/yr)
cf_flat=zeros(4,life+1); cf_flat(:,1)=-inv';
cf_dyn =zeros(4,life+1); cf_dyn(:,1) =-inv';
for yr=1:life
    cf_flat(:,yr+1)=cf_flat(:,yr)+nsav';
    cf_dyn(:,yr+1) =cf_dyn(:,yr)+gsav'*(1-0.005)^yr*(1.03)^yr-(om_r*inv)';
end

%% 6. [BONUS] METERING POLICY
sav_m=[sc_ann*tariff+ex_ann*2.50, gen_ann*2.50, sc_ann*tariff];
inv0=pve*(1+bos); pb_m=inv0./max(sav_m-om_r*inv0,1);

%% 7. [BONUS] SENSITIVITY (payback of S4)
pv_rng=pv_c*(0.7:0.05:1.3); bt_rng=batt_cost*(0.7:0.05:1.3); tr_rng=tariff*(0.8:0.05:1.2);
calc_pb=@(pc,bc,tr) ((pv_opt*pc+batt_opt*bc)*(1+bos)-subsidy) / ...
    max((gsav(4))*(tr/tariff)-om_r*((pv_opt*pc+batt_opt*bc)*(1+bos)-subsidy),1);
pb_pv=arrayfun(@(x)calc_pb(x,batt_cost,tariff),pv_rng);
pb_bt=arrayfun(@(x)calc_pb(pv_c,x,tariff),bt_rng);
pb_tr=arrayfun(@(x)calc_pb(pv_c,batt_cost,x),tr_rng);

%% 8. CONSOLE OUTPUT
sc_lbl={'Solar','Sol+BESS','Solar+Sub','Sol+B+Sub'};
fprintf('==== BESS | Bhavnagar PGVCL | %.1fkWp + %dkWh ====\n',pv_opt,batt_opt);
fprintf('Daily grid (no batt): %.2fkWh | Opt batt: %dkWh (%.1f usable)\n',grid0,batt_opt,batt_opt*DoD);
fprintf('Additional savings  : INR %.0f/yr | Batt payback: %.1f yr\n\n',add_sav(ib),be/add_sav(ib));
fprintf('%-14s %10s %10s %10s %10s\n','Scenario',sc_lbl{:});
fprintf('%-14s %10.0f %10.0f %10.0f %10.0f\n','Investment(INR)',inv);
fprintf('%-14s %10.0f %10.0f %10.0f %10.0f\n','Net Sav(INR/yr)',nsav);
fprintf('%-14s %10.1f %10.1f %10.1f %10.1f\n','Payback(yr)',pb);
fprintf('%-14s %10.0f %10.0f %10.0f %10.0f\n','25yr Profit',cf_flat(:,end)');
fprintf('\nMetering: Net=INR%.0f/yr(%.1fyr) | Gross=INR%.0f/yr(%.1fyr) | NoExp=INR%.0f/yr(%.1fyr)\n',...
    sav_m(1),pb_m(1),sav_m(2),pb_m(2),sav_m(3),pb_m(3));
fprintf('VERDICT: Solar+Subsidy = %.1fyr payback. BESS uneconomical at INR%d/kWh.\n',pb(3),batt_cost);

%% 9. FIGURE 1 — Core BESS (2×2)
C=[0.2 0.7 1.0;1.0 0.3 0.5;0.2 1.0 0.5;1.0 0.7 0.1];
figure('Color','w','Position',[30 30 1280 800]);
sgtitle('Task 4: BESS Sizing | Bhavnagar (PGVCL)','FontSize',13,'FontWeight','bold');

subplot(2,2,1); hold on;  % SOC profiles
sc=[0.2 0.8 1;0.6 0.3 1;0.2 1 0.4;1 0.4 0.1]; ps=[3 5 7 10];
for k=1:4, plot(hours,soc_all(ps(k),:),'LineWidth',2,'Color',sc(k,:),...
    'DisplayName',sprintf('%dkWh(%.1fuse)',ps(k),ps(k)*DoD)); end
xlabel('Hour'); ylabel('SOC (kWh)'); title('Battery SOC Profiles');
legend('Location','nw','FontSize',8); xlim([0 23]); set(gca,'XTick',0:4:23); grid on;

subplot(2,2,2); hold on;  % Energy flow (reconstruct for batt_opt)
st=batt_opt*DoD*0.2; gh=zeros(1,24);
for h=1:24
    net=solar_hour(h)-load_kW(h);
    if net>0, st=st+min(net*sqrt(batt_eff),batt_opt*DoD-st);
    else, dc=min(abs(net),st*sqrt(batt_eff)); st=st-dc/sqrt(batt_eff); gh(h)=abs(net)-dc; end
end
fill([hours fliplr(hours)],[min(load_kW,solar_hour) zeros(1,24)],[0.2 1 0.4],'FaceAlpha',.25,'EdgeColor','none');
plot(hours,load_kW,'LineWidth',2.2,'Color',[1 0.2 0.6]);
plot(hours,solar_hour,'LineWidth',2.2,'Color',[0.2 1 0.4]);
plot(hours,gh,':','LineWidth',2,'Color',[1 0.4 0.1]);
xlabel('Hour'); ylabel('kW'); title(sprintf('Energy Flow — %dkWh Battery',batt_opt));
legend('Self-use','Load','Solar','Grid import','Location','nw','FontSize',8);
xlim([0 23]); set(gca,'XTick',0:4:23); grid on;

subplot(2,2,3);  % Savings vs size
bar(batt_sizes,add_sav/1000,'FaceColor',[0 0.8 1],'EdgeColor','none'); hold on;
xline(batt_opt,'--r','LineWidth',2);
text(batt_opt+.3,max(add_sav/1000)*.9,sprintf('Opt\n%dkWh',batt_opt),'Color','r','FontWeight','bold','FontSize',8);
xlabel('Battery (kWh)'); ylabel('Add. Savings (INR k/yr)'); title('Additional Annual Savings'); grid on;

subplot(2,2,4);  % Marginal gain
plot(batt_sizes,marg_gain/1000,'-s','LineWidth',2.2,'Color',[1 0.7 0.1],'MarkerFaceColor',[1 0.7 0.1]); hold on;
yline(batt_cost/25/1000,'--k','LineWidth',1.5); xline(batt_opt,'--r','LineWidth',1.5);
xlabel('Battery (kWh)'); ylabel('Marginal Gain (INR k)'); title('Marginal Gain — Diminishing Returns');
legend('Marginal Gain','Min Viable','Location','ne','FontSize',8); xlim([1 15]); grid on;

%% 10. FIGURE 2 — Investment, Cash Flow, Metering, Degradation (2×2)
figure('Color','w','Position',[30 30 1280 800]);
sgtitle('Task 4 (Extended): Investment & Policy Analysis | Bhavnagar','FontSize',13,'FontWeight','bold');

subplot(2,2,1);  % Cash flow flat vs dynamic
yrs=0:life; lbl=[sc_lbl, {'Solar-dyn','Sol+Sub-dyn'}];
for i=1:4, plot(yrs,cf_flat(i,:)/1000,'LineWidth',2,'Color',C(i,:)); hold on; end
for i=[1 3], plot(yrs,cf_dyn(i,:)/1000,'--','LineWidth',1.5,'Color',C(i,:)*0.7); end
yline(0,'k'); xlabel('Year'); ylabel('Cum. Cash Flow (INR k)'); title('25-yr Cash Flow: Flat vs Dynamic');
legend(lbl,'Location','nw','FontSize',7); xlim([0 25]); grid on;

subplot(2,2,2);  % Payback bars
b2=bar(pb,'FaceColor','flat','EdgeColor','none','BarWidth',0.6);
for i=1:4, b2.CData(i,:)=C(i,:); end
set(gca,'XTickLabel',sc_lbl,'FontSize',9); ylabel('Payback (yr)'); title('Simple Payback — All Scenarios');
yline(10,'--k'); for i=1:4, text(i,pb(i)+.2,sprintf('%.1fyr',pb(i)),'HorizontalAlignment','center','FontWeight','bold','FontSize',9); end
grid on;

subplot(2,2,3);  % Metering
b3=bar(sav_m/1000,'FaceColor','flat','EdgeColor','none','BarWidth',0.6);
mc=[0.2 1 0.5;0.2 0.7 1;1 0.4 0.1]; for i=1:3, b3.CData(i,:)=mc(i,:); end
set(gca,'XTickLabel',{'Net Metering','Gross Metering','No Export'},'FontSize',9);
ylabel('Annual Savings (INR k)'); title('Metering Policy Comparison');
for i=1:3, text(i,sav_m(i)/1000+.5,sprintf('INR%.1fk\n%.1fyr',sav_m(i)/1000,pb_m(i)),...
    'HorizontalAlignment','center','FontWeight','bold','FontSize',8); end
grid on;

subplot(2,2,4);  % Degradation impact
ypts=[5 10 15 20 25];
bd=bar(ypts,[cf_flat(3,ypts+1);cf_dyn(3,ypts+1)]'/1000,'grouped','EdgeColor','none');
bd(1).FaceColor=[0.2 1 0.5]; bd(2).FaceColor=[0.1 0.6 0.3];
xlabel('Year'); ylabel('Cum. Profit (INR k)'); title('Degradation Impact (Solar+Sub)');
legend('Flat (no degrad.)','Dynamic (0.5%/yr + 3%/yr tariff)','Location','nw','FontSize',8); grid on;

%% 11. FIGURE 3 — Sensitivity (1×3)
figure('Color','w','Position',[30 30 1280 440]);
sgtitle(sprintf('Task 4 [BONUS]: Sensitivity Analysis — Base payback %.1fyr',pb(4)),'FontSize',12,'FontWeight','bold');
pcts={(pv_rng/pv_c-1)*100,(bt_rng/batt_cost-1)*100,(tr_rng/tariff-1)*100};
pbs={pb_pv,pb_bt,pb_tr}; clrs={[0.2 0.7 1],[0.6 0.3 1],[0.2 1 0.4]};
xlbs={'PV Cost Change (%)','Battery Cost Change (%)','Tariff Change (%)'};
titls={'PV Cost Sensitivity','Battery Cost Sensitivity','Tariff Sensitivity'};
for i=1:3
    subplot(1,3,i);
    plot(pcts{i},pbs{i},'-o','LineWidth',2.2,'Color',clrs{i},'MarkerFaceColor',clrs{i},'MarkerSize',5); hold on;
    yline(pb(4),'--k','LineWidth',1.5); xline(0,'--','Color',[.6 .6 .6]);
    xlabel(xlbs{i}); ylabel('Payback (yr)'); title(titls{i}); grid on;
end
