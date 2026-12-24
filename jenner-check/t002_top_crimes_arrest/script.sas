/*add date and time formats for each uploaded datasets*/
data chicago2016_time;
set chicago_crime2016;
Date_n = input(Date, MMDDYY10.);
Time_n = input(Time, time.);
Month = input(Date, MMDDYY10.);
drop n;
format Date_n mmddyy10.;
format time_n HHMM.;
format Month MONYY.;
Population = 2720275;

data chicago2017_time;
set chicago_crime2017;
Date_n = input(Date, MMDDYY10.);
Time_n = input(Time, time.);
Month = input(Date, MMDDYY10.);
format Date_n mmddyy10.;
format time_n HHMM.;
format Month MONYY.;
Population = 2716450; /*census bureau*/
drop X;

data chicago2018_time;
set chicago_crime2018;
Date_n = input(Date, MMDDYY10.);
Time_n = input(Time, time.);
Month = input(Date, MMDDYY10.);
format Date_n mmddyy10.;
format time_n HHMM.;
format Month MONYY.;
Population = 2687700; 
drop X;
run;

/*Combine datasets by date*/
proc sort data = chicago2016_time;
by Date_n;
proc sort data = chicago2017_time;
by Date_n;
proc sort data = chicago2018_time;
by Date_n;
data chicago_crimes_merge;
merge chicago2016_time chicago2017_time chicago2018_time;
by Date_n;
run;

/*Add Seasons and weather type*/
data chicago_crimes;
set chicago_crimes_merge;
drop X;
if month(Date_n) >= 3 and month(Date_n) <= 5 then season = 'Spring';
else if month(Date_n) >= 6 and month(Date_n) <= 8 then season = 'Summer';
else if month(Date_n) >= 9 and month(Date_n) <= 11 then season = 'Fall';
else season = 'Winter';
if season = 'Spring' or season = 'Summer' then Weather = 'warm';
else Weather = 'cool'; /*winter and fall are chillier*/
run;

/*the most common crimes*/
proc freq data = chicago_crimes order=freq noprint;
tables Primary_type / nocum
out = freq_type;
run;

/*delete other offense since it is too broad and it has too many descriptions*/
data top_crimes;
set freq_type;
if Primary_Type = 'OTHER OFFENSE' then delete;
proc print;
run;


/*pie chart for crimes*/
proc gchart data = top_crimes;
title 'The Most Reported Crimes in Chicago 2016-2018';
pie primary_type/ sumvar= count percent= inside slice= arrow;
run;

/*narrow the main dataset to the crimes from the pie chart*/
data chicago_most_frequent;
set chicago_crimes;
where Primary_Type = 'THEFT'| Primary_Type = 'BATTERY' |Primary_Type = 'CRIMINAL DAMAGE' |
Primary_Type = 'MOTOR VEHICLE THEFT' |Primary_Type = 'ASSAULT' | Primary_Type = 'DECEPTIVE PRACTICE' |
Primary_Type = 'ROBBERY' |Primary_Type = 'NARCOTICS'|Primary_Type = 'BURGLARY';
run;


/*Contingency table for the most common arrest crimes and arrest*/
proc freq data = chicago_most_frequent order= freq;
title 'The Most Reported Crimes in Chicago by Arrest';
tables Primary_type*arrest / nocum chisq expected deviation nopercent out = arrest_freq outpct plots=mosaicplot;
run;

/* bar graph on arrest status by crime*/
proc sgplot data = arrest_freq;
title 'Bar Graph on Arrest Percentages in Primary Types';
vbar Primary_type / response=pct_row datalabel;
where arrest = 'TRUE';
run;



/* Contingency tables for the most common arrest crimes and arrest status separated by weather*/
proc sort data = chicago_most_frequent;
by weather;
proc freq data = chicago_most_frequent order= freq;
title 'The Most Reported Crimes in Chicago by Arrest';
tables Primary_type*arrest / nocum chisq expected deviation nocol out = arrest_freq2 outpct;
by weather;
run;


/* bar graph on arrest percentages by primary type grouped by weather (from the tables above) */
proc sgplot data = arrest_freq2;
title 'Bar Graph on Arrest Percentages in Primary Types by Weather';
vbar Primary_type / response=pct_row group= weather groupdisplay=cluster datalabel;
where arrest = 'TRUE';
run;



/*contingency table on primary types of crime and weather when arrests have been made*/
proc freq data = chicago_most_frequent order= freq;
title 'The Most Reported Crimes in Chicago by temperature';
tables Primary_type*weather / chisq expected deviation nopercent nocol out = temp_freq outpct;
where arrest = 'TRUE';
run;


/*bar graph on arrest percentage by crime by weather*/
proc sgplot data = temp_freq;
title 'Bar Graph on Arrest Percentages by Weather';
vbar Primary_type / group = weather groupdisplay=cluster response= pct_row;
run;
