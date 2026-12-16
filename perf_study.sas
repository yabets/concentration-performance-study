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



