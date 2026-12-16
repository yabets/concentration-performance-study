libname datasets '$HOME/concentration-performance-study/';

/* Import data */
options validvarname=v7;
PROC IMPORT DATAFILE= '$HOME/concentration-performance-study/concentration.csv' 
            OUT= datasets.concentration
            DBMS=DLM REPLACE;
     DELIMITER=',';
     GETNAMES=YES;
     DATAROW=2; 
RUN;


proc print data=datasets.concentration;
run;


/* Statistics summary  */
proc summary data=datasets.concentration print;
 class environment caffeine;
	var sleep_hours concentration;
run;

proc summary data=datasets.concentration print;
	var sleep_hours concentration;
run;

proc freq data=datasets.concentration;
	table environment caffeine;
run;

proc sgplot data=datasets.concentration;
	scatter y=concentration x=sleep_hours;
run;

proc sgplot data=datasets.concentration;
	vbox concentration / category=environment;
run;

proc sgplot data=datasets.concentration;
	vbox concentration / category=caffeine;
run;



/* Additive multiple linear regression  */
proc reg data=datasets.concentration plots=residuals;
	model concentration = sleep_hours / clb;
run;

proc reg data=datasets.concentration;
	model concentration = sleep_hours caffeine;
run;

proc reg data=datasets.concentration;
	model concentration = sleep_hours caffeine environment;
run;

proc glm data=datasets.concentration PLOTS =( DIAGNOSTICS RESIDUALS ( SMOOTH ));
	class caffeine(ref="1") environment;
	model concentration = sleep_hours caffeine environment / solution;
run;


/* post-hoc analyse */
proc corr data=datasets.concentration;
	var concentration sleep_hours environment caffeine;
run;

proc reg data=datasets.concentration;
	model concentration = sleep_hours caffeine environment / vif;
run;

/* compute leverage */
proc glm data=datasets.concentration PLOTS =( DIAGNOSTICS RESIDUALS ( SMOOTH ));
	class caffeine(ref="1") environment;
	model concentration = sleep_hours caffeine environment;
	output out=lev h=leverage;
run;

data lev;
	set lev;
	i = _n_;
run;

proc means data=lev sum mean n;
   var leverage;
run;

proc sgplot data=lev;
	scatter x=i y=leverage;
	refline 0.05 / axis=y lineattrs=(pattern=dash);
run;

/* data transformation */
proc stdize data=datasets.concentration out=conc_sleep_c method=mean;
	var sleep_hours;
run;

/* Final model */
proc glm data=conc_sleep_c PLOTS =( DIAGNOSTICS RESIDUALS ( SMOOTH ));
	class caffeine(ref="1") environment;
	model concentration = sleep_hours caffeine environment / solution;
run;


/* A new student who had an average sleep of 6.3 hours during the previous three nights,
has to study in the nature sounds room, and has to drink a caffeinated drink. How
will this student perform on the concentration test?  */
proc means data=datasets.concentration;
	var sleep_hours;
	output out=stat mean=avg_sleep;
run;

data newobs;
	set work.stat(keep=avg_sleep);
	environment = 4;
	caffeine = 1;
	sleep_hours = 6.3 - avg_sleep;
	concentration=.;
run;

data concentration2;
	set conc_sleep_c newobs;
run;

proc print data=concentration2;
run;

proc glm data=concentration2;
	class caffeine environment;
	model concentration = sleep_hours caffeine environment / solution;
	output out=newobspred(where=(concentration=.)) predicted=pred lcl=lower ucl=upper ;
run;
	
proc print data=newobspred;
run;

