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
	class caffeine environment;
	model concentration = sleep_hours caffeine environment / solution;
run;

/* A new student who had an average sleep of 6.3 hours during the previous three nights,
has to study in the nature sounds room, and has to drink a caffeinated drink. How
will this student perform on the concentration test?  */
data newobs;
	input environment caffeine sleep_hours concentration;
	datalines;
	4 1 6.3 .
run;

data concentration2;
	set datasets.concentration newobs;
run;

proc print data=concentration2;
run;

proc glm data=concentration2;
	class caffeine environment;
	model concentration = sleep_hours caffeine environment / solution;
	output out=newobspred(where=(concentration=.)) ucl=upper lcl=lower predicted=pred;
run;
	
/* proc reg data=concentration2; */
/* 	model concentration = sleep_hours caffeine environment; */
/* 	output out=newobspred(where=(concentration=.)) ucl=upper lcl=lower prediced=pred; */
/* run; */
	
proc print data=newobspred;
run;

