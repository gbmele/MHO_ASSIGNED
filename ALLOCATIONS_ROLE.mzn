%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% ROLE LAYER  
%            later on call this the ROLE layer
% alloc determines who is AM / PM / C
%
% role determines who is:
%   SS
%   INC
%   OC
%
% Rules:
%
%   exactly one SSU per day
%   exactly one INC per day
%   exactly one OC per day
%
%   SSU must be AM
%   INC must be AM
%   OC  must be PM
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

enum ROLE = { NONE, SSU, INC, OC , STAR_AM, STAR_PM, RES_AM, RES_PM};

array[docs,1..DAYS] of var ROLE: role;


%%TEMP CHANNEL TO ALLOW ROSTER ZERO TO WORK


constraint forall(doc in docs,day in days) (set_ROLE(doc,0,15,0,15,0,15,    0,15, 0,15, 0,15, 0,15));


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% DAILY COVERAGE
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

constraint forall(day in days) (sum(doc in docs)(bool2int(role[doc,day] = SSU)) = 1);

constraint forall(day in days) (sum(doc in docs)(bool2int(role[doc,day] = INC)) = 1);

constraint forall(day in days) (sum(doc in docs)(bool2int(role[doc,day] =  OC)) = 1);


constraint forall(day in days) (sum(doc in docs)(bool2int(role[doc,day] = STAR_AM)) = 1);
constraint forall(day in days) (sum(doc in docs)(bool2int(role[doc,day] = STAR_PM)) = 1);
constraint forall(day in days) (sum(doc in docs)(bool2int(role[doc,day] = RES_AM )) = 1);
constraint forall(day in days) (sum(doc in docs)(bool2int(role[doc,day] = RES_PM )) = 1);

%constraint sum(doc in docs)(bool2int(role[doc,day] = STAR_AM)) = bool2int(sum(doc in docs)(alloc[doc,day,AM]) >= 4);
%% if 3 no STAR_AM, IF >=4 then STAR_AM is on... 

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% CHANNEL SIC -> ALLOC
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

constraint forall(doc in docs, day in days)
    (role[doc,day] = SSU -> alloc[doc,day,AM] = 1);

constraint forall(doc in docs, day in days)
    (role[doc,day] = INC -> alloc[doc,day,AM] = 1);

constraint forall(doc in docs, day in days)
    (role[doc,day] = OC -> alloc[doc,day,PM]  = 1);


constraint forall(doc in docs, day in days)
    (role[doc,day] = STAR_AM -> alloc[doc,day,AM]  = 1);
constraint forall(doc in docs, day in days)
    (role[doc,day] = STAR_PM -> alloc[doc,day,PM]  = 1);
constraint forall(doc in docs, day in days)
    (role[doc,day] = RES_AM -> alloc[doc,day,AM]  = 1);
constraint forall(doc in docs, day in days)
    (role[doc,day] = RES_PM -> alloc[doc,day,PM]  = 1);


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% COUNTS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

array[docs] of var 0..DAYS: n_ssu;
array[docs] of var 0..DAYS: n_inc;
array[docs] of var 0..DAYS: n_occ;

array[docs] of var 0..DAYS: n_star_am;
array[docs] of var 0..DAYS: n_star_pm;
array[docs] of var 0..DAYS: n_res_am;
array[docs] of var 0..DAYS: n_res_pm;



constraint forall(doc in docs)(
    n_ssu[doc] =
        sum(day in days)(
            bool2int(role[doc,day] = SSU)
        )
);

constraint forall(doc in docs)(
    n_inc[doc] =
        sum(day in days)(
            bool2int(role[doc,day] = INC)
        )
);

constraint forall(doc in docs)(
    n_occ[doc] = sum(day in days)(bool2int(role[doc,day] = OC)));
    
    
constraint forall(doc in docs)(
    n_star_am[doc] = sum(day in days)(bool2int(role[doc,day] = STAR_AM)));
constraint forall(doc in docs)(
    n_star_pm[doc] = sum(day in days)(bool2int(role[doc,day] = STAR_PM)));
constraint forall(doc in docs)(
    n_res_am[doc] = sum(day in days)(bool2int(role[doc,day] = RES_AM)));
constraint forall(doc in docs)(
    n_res_pm[doc] = sum(day in days)(bool2int(role[doc,day] = RES_PM)));
    

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% TARGETS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

array[docs] of var int: target_ssu;
array[docs] of var int: target_inc;
array[docs] of var int: target_occ;

array[docs] of var int: target_star_am;
array[docs] of var int: target_star_pm;
array[docs] of var int: target_res_am;
array[docs] of var int: target_res_pm;




array[docs] of var int: min_ssu;
array[docs] of var int: min_inc;
array[docs] of var int: min_occ;

array[docs] of var int: min_star_am;
array[docs] of var int: min_star_pm;
array[docs] of var int: min_res_am;
array[docs] of var int: min_res_pm;



constraint forall(doc in docs)(
    n_ssu[doc] >= min_ssu[doc]
    /\
    n_ssu[doc] <= target_ssu[doc]
);

constraint forall(doc in docs)(
    n_inc[doc] >= min_inc[doc]
    /\
    n_inc[doc] <= target_inc[doc]
);

constraint forall(doc in docs)(
    n_occ[doc] >= min_occ [doc] /\ n_occ[doc] <= target_occ[doc]);


constraint forall(doc in docs)(
    n_star_am[doc] >= min_star_am [doc] /\ n_star_am[doc] <= target_star_am[doc]);
constraint forall(doc in docs)(
    n_star_pm[doc] >= min_star_pm [doc] /\ n_star_pm[doc] <= target_star_pm[doc]);
constraint forall(doc in docs)(
    n_res_am[doc] >= min_res_am [doc] /\ n_res_am[doc] <= target_res_am[doc]);
constraint forall(doc in docs)(
    n_res_pm[doc] >= min_res_pm [doc] /\ n_res_pm[doc] <= target_res_pm[doc]);




%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% GAPS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%these three are uncommented in roster_zero as that is the min run when using SIC instead of ROLE
%int: min_ssu_gap = 2;
%int: min_inc_gap = 2;
%int: min_oc_gap  = 9;

int: min_star_am_gap = 3;
int: min_star_pm_gap = 3;
int: min_res_am_gap = 3;
int: min_res_pm_gap = 3;


constraint
forall(doc in docs,
       day in 1..DAYS-min_ssu_gap+1)(
    sum(d in day..day+min_ssu_gap-1)(
        bool2int(role[doc,d] = SSU)
    ) <= 1
);

constraint
forall(doc in docs,
       day in 1..DAYS-min_inc_gap+1)(
    sum(d in day..day+min_inc_gap-1)(
        bool2int(role[doc,d] = INC)
    ) <= 1
);
%more roles
constraint
forall(doc in docs,
       day in 1..DAYS-min_star_am_gap+1)(sum(d in day..day+min_star_am_gap-1)(bool2int(role[doc,d] = STAR_AM)) <= 1);


constraint
forall(doc in docs,
       day in 1..DAYS-min_star_pm_gap+1)(sum(d in day..day+min_star_pm_gap-1)(bool2int(role[doc,d] = STAR_PM)) <= 1);
constraint
forall(doc in docs,
       day in 1..DAYS-min_res_am_gap+1)(sum(d in day..day+min_res_am_gap-1)(bool2int(role[doc,d] = RES_AM)) <= 1);
constraint
forall(doc in docs,
       day in 1..DAYS-min_res_pm_gap+1)(sum(d in day..day+min_res_pm_gap-1)(bool2int(role[doc,d] = RES_PM)) <= 1);



%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% FAIRNESS SETTER
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

predicate set_ROLE(
    docs: doc,
    int: minSSU,
    int: targetSSU,
    int: minINC,
    int: targetINC,
    int: minOC,
    int: targetOC,
    int: minSTARAM,
    int: targetSTARAM,
    int: minSTARPM,
    int: targetSTARPM,
    int: minRESAM,
    int: targetRESAM,
    int: minRESPM,
    int: targetRESPM


) =
(
    min_ssu[doc]    = minSSU
    /\
    target_ssu[doc] = targetSSU

    /\
    min_inc[doc]    = minINC
    /\
    target_inc[doc] = targetINC

    /\
    min_oc[doc]     = minOC
    /\
    target_occ[doc]  = targetOC /\

    min_star_am[doc] = minSTARAM /\ target_star_am[doc] = targetSTARAM  /\

    min_star_pm[doc] = minSTARPM /\ target_star_pm[doc] = targetSTARPM  /\

    min_res_am[doc] = minRESAM /\ target_res_am[doc] = targetRESAM  /\

    min_res_pm[doc] = minRESPM /\ target_res_pm[doc]= targetRESPM 


);

output [
  "SSU,"
  ++ concat([
       concat([show(d)
               | d in docs
               where fix(role[d,day])=SSU])
       ++ ","
       | day in days
     ])
  ++ "\n\n",

  "INC,"
  ++ concat([
       concat([show(d)
               | d in docs
               where fix(role[d,day])=INC])
       ++ ","
       | day in days
     ])
  ++ "\n\n",

  "OC,"
  ++ concat([
       concat([show(d)
               | d in docs
               where fix(role[d,day])=OC])
       ++ ","
       | day in days
     ])
  ++ "\n",

  "STAR_AM,"
  ++ concat([
       concat([show(d)
               | d in docs
               where fix(role[d,day])=STAR_AM])
       ++ ","
       | day in days
     ])
  ++ "\n",
  
    "STAR_PM,"
  ++ concat([
       concat([show(d)
               | d in docs
               where fix(role[d,day])=STAR_PM])
       ++ ","
       | day in days
     ])
  ++ "\n",
  
    "RES_AM,"
  ++ concat([
       concat([show(d)
               | d in docs
               where fix(role[d,day])=RES_AM])
       ++ ","
       | day in days
     ])
  ++ "\n",
  
    "RES_PM,"
  ++ concat([
       concat([show(d)
               | d in docs
               where fix(role[d,day])=RES_PM])
       ++ ","
       | day in days
     ])
  ++ "\n"
];

%% ALLROLE COUNTS
output [     
  show(d)     
  ++ " \t\tS = " ++ show(n_ssu[d])     
  ++ " \tI = " ++ show(n_inc[d])     
  ++ " \tOC = " ++ show(n_occ[d])     
  ++ " \tSTAR_AM = " ++ show(n_star_am[d])     
  ++ " \tSTAR_PM = " ++ show(n_star_pm[d])     
  ++ " \tRES_AM = " ++ show(n_res_am[d])     
  ++ " \tRES_PM = " ++ show(n_res_pm[d])     
  ++ "\n "     
  | d in docs       
  ];     






