%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% BOOLEAN ARRAY + HALF REIFICATION
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

array[docs,1..DAYS] of var bool: star_am;

% STAR_AM requires a rostered AM shift
constraint forall(doc in docs, day in 1..DAYS)
  (star_am[doc,day] -> roster[doc,day,a]);

% Exactly one STAR_AM when 4+ AM doctors
constraint forall(day in 1..DAYS)(
    sum(doc in docs)(bool2int(star_am[doc,day])) =
    
    bool2int(sum(doc in docs)(bool2int(roster[doc,day,a])) >= 4));


% Derived count per doctor
array[docs] of var 0..DAYS: n_star_am =
[
    sum(day in 1..DAYS)(bool2int(star_am[doc,day]))
    | doc in docs
];

% Sliding window: at most once every 3 days
int: star_am_gap = 3;
constraint forall(doc in docs,day in 1..DAYS-star_am_gap+1)
(sum(k in day..day+star_am_gap-1)(bool2int(star_am[doc,k])) <= 1);


%%RESUS_AM
array[docs,1..DAYS] of var bool: resus_am;

constraint forall(doc in docs, day in 1..DAYS)  (resus_am[doc,day] -> roster[doc,day,a]);

constraint forall(day in 1..DAYS)                (sum(doc in docs)(bool2int(resus_am[doc,day])) = 1);

array[docs] of var 0..DAYS: n_resus_am = [sum(day in 1..DAYS)(bool2int(resus_am[doc,day])) | doc in docs];

int: resus_am_gap = 3;
constraint forall(doc in docs,day in 1..DAYS-resus_am_gap+1)
(sum(k in day..day+resus_am_gap-1)(bool2int(resus_am[doc,k])) <= 1);
%%END RESUS_AM

%%RESUS_PM
%%END RESUS_PM


%%%% SET_RS %%%%%
predicate set_RS(docs:doc,int:sa_min,int: sa_max, int:ra_min, int:ra_max)=
  n_star_am[doc] in sa_min..sa_max /\
  n_resus_am[doc] in ra_min..ra_max  
  
  ;%END 
  
constraint forall(doc in docs)(set_RS(doc,0,10, 0,10)); 


%% one and oneonly

% STAR_AM and Resus_am cannot also be SSU or INC
constraint forall(doc in docs, day in 1..DAYS)(
    bool2int(ssu[doc,day]) +
    bool2int(inc[doc,day]) +
    bool2int(star_am[doc,day]) +
    bool2int(resus_am[doc,day]) 
    <= 1
);





output ["\nSTAR_AM\n"];
output [
    show([doc | doc in docs
          where fix(star_am[doc,day])] )
    ++ ","
    | day in 1..DAYS
];

output ["\nRESUS_AM\n"];
output [
    show([doc | doc in docs
          where fix(resus_am[doc,day])] )
    ++ ","
    | day in 1..DAYS
];



output ["\n\nCOUNTS\n"];

output [
    show(doc)
    ++ " = "
    ++   "star_am "  ++ show(n_star_am[doc])  
    ++ "\tresus_am " ++ show(n_resus_am[doc])
    ++ "\n"
    | doc in docs
];


%%%%%%%%% 1D array  - OMG this is so powerful!!!!!

array[1..DAYS] of var docs: ssu_doc;
array[1..DAYS] of var docs: star_am_doc;

array[docs] of var 0..DAYS: n_ssu      = [count(ssu_doc, doc)     | doc in docs];
array[docs] of var 0..DAYS: n_str_am =   [count(star_am_doc, doc) | doc in docs];
   
constraint forall(day in 1..DAYS)((roster[    ssu_doc[day], day,a]));
constraint forall(day in 1..DAYS) ((roster[star_am_doc[day], day,a]));



constraint forall(day in 1..DAYS)(alldifferent([ssu_doc[day],star_am_doc[day]]));   
%%%%%

predicate set_sss(docs:doc,int: smin,int:smax, int:sam_min, int:sam_max)=
    n_ssu[doc] in smin..smax /\
    n_str_am[doc] in sam_min..sam_max ;

%%%%%                  
            
constraint forall(doc in docs)(set_sss(doc,0,4, 0,4));            
            
output["\n" ++ show(ssu_doc) ++ "\n"];

%output["\n" ++ show(star_am_doc) ++ "\n"];
output["\(doc) SSU-\(n_ssu[doc]) STAR-\(n_str_am[doc])\n" | doc in docs];
output["\n\n\n\n\n\n"];
output["\(star_am_doc[day])," | day in 1..DAYS];
