*Binary classification using logistic regression;

*Template for the stepwise confusion matrix;
PROC TEMPLATE;
DEFINE CROSSTABS BASE.FREQ.CROSSTABFREQS;
	DEFINE HEADER MYHEADER;
	TEXT 'Confusion Matrix';
	END;
	DEFINE HEADER ROWSHEADER;
	TEXT 'Predicted values';
	END;
	DEFINE HEADER COLSHEADER;
	TEXT 'Actual class';
	END;

rows_header=ROWSHEADER;
cols_header=COLSHEADER;
header MYHEADER;
	
END;
RUN;

*Prepare data;
DATA HEART(where=(AgeCHDdiag is not null)) ;
SET HEART_MOCK;
BMI=(WEIGHT/HEIGHT**2)*703;
if Height = . then delete;
if Weight = . then delete;
if Smoking = . then delete;
if cholesterol = . then delete;
RUN;

PROC CONTENTS DATA=HEART;
RUN;

*frequencies;
PROC FREQ DATA=HEART;
TABLE Status Sex / NOCUM;
RUN;

*descriptive statistics;
Title '';
PROC MEANS DATA=HEART MAXDEC=2 N Mean Median stddev Min Max;
VAR AgeCHDdiag Cholesterol Diastolic Systolic Smoking BMI;
RUN;

*correlations between variables;
PROC CORR DATA=HEART NOSIMPLE;
VAR AgeCHDdiag Cholesterol Diastolic Systolic Smoking BMI ;
RUN;

*multicollinearity diagnostics;
PROC REG DATA=HEART Plots=None;
MODEL BMI = AgeCHDdiag Cholesterol Diastolic Systolic Smoking / VIF TOL;
RUN;

/*logistic regression */
Title 'Logistic regression';
PROC LOGISTIC DATA=HEART;
	CLASS Sex
		/ PARAM=ref;
	MODEL Status(EVENT='Alive')=Sex AgeCHDdiag Diastolic Systolic BMI 
		Smoking Cholesterol / LINK=logit TECHNIQUE=fisher;
RUN;

Title 'Stepwise Logistic regression';
PROC LOGISTIC DATA=HEART;
	CLASS Sex
		/ PARAM=ref;
	MODEL Status(EVENT='Alive')=Sex AgeCHDdiag Diastolic Systolic BMI 
		Smoking Cholesterol / SELECTION=stepwise LINK=logit  OUTROC=test_roc TECHNIQUE=fisher;
		OUTPUT OUT=stepwisepredicted P=P PREDPROBS=I;
RUN;

*confusion matrix;
PROC FREQ DATA=stepwisepredicted;
TABLES _INTO_*_FROM_ / NOPERCENT NOCUM NOCOL NOROW ;
RUN;

