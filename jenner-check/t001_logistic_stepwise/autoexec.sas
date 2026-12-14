options obs=100; /* cap input rows for the captured run */

/* stand-in for SASHELP.HEART: 80 deterministic rows with the same variable names */
data heart_mock;
  length Status $8 Sex $8;
  do i = 1 to 80;
    Sex = ifc(mod(i,2)=0, 'Female', 'Male');
    AgeCHDdiag = 40 + mod(i*7, 30);
    Height = 60 + mod(i*5, 14);
    Weight = 120 + mod(i*13, 90);
    Smoking = mod(i*3, 25);
    Cholesterol = 160 + mod(i*17, 120);
    Diastolic = 70 + mod(i*11, 35);
    Systolic = 105 + mod(i*19, 60);
    if mod(i*7 + floor(i/3), 5) < 2 or (Systolic > 150 and mod(i,2)=0) then Status = 'Dead'; else Status = 'Alive';
    output;
  end;
  drop i;
run;
