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


/***********************************************************/


/*count incidents by date*/
proc freq data=chicago_crimes noprint;
tables date_n*season*weather/ nopercent nocum
out = freq;
data chicago_num; /*rename count of crime incidents*/
set freq;
number_of_crimes = count;
drop count percent;
run;

/*count arrests made by date*/
proc freq data=chicago_crimes noprint;
tables date_n*weather*Arrest/ nopercent nocum
out = freq_arrest;
where Arrest ='TRUE';
data chicago_arrests; /*rename count to number of arrests*/
set freq_arrest;
number_of_arrests = count; 
drop count percent;
run;

/*join arrest and crime counts to calculate percents*/
proc sort data = chicago_num;
by date_n;
proc sort data = chicago_arrests;
by date_n;
data chicago_arrest_ratio;
merge chicago_num chicago_arrests;
by Date_n;
if missing(number_of_arrests) then number_of_arrests = 0;
pct = number_of_arrests/number_of_crimes;
Arrest_Percentage = pct* 100;
run;

/*timeplot for arrest percentage by date*/
axis1 label= ('Date' h=1 f=swiss);
axis2 label= ('Arrest Percentage' h=1 f=swiss);
symbol interpol= join;
proc gplot data = chicago_arrest_ratio;
plot arrest_percentage*Date_n / haxis= axis1 vaxis= axis2;
run; 

proc print data = chicago_arrest_ratio;
where Date_n between '28Dec2016'd and '28Feb2017'd;
run;

/*time plot for january 2017*/
axis1 label= ('Date' h=1 f=swiss);
axis2 label= ('Arrest Percentage' h=1 f=swiss);
symbol interpol= join;
proc gplot data = chicago_arrest_ratio;
plot arrest_percentage*Date_n / haxis= axis1 vaxis= axis2;
where Date_n between '01Dec2016'd and '28Feb2017'd;
run; 


