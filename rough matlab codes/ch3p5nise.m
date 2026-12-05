'(ch3p5)';
'Non LTI';
A=[0 1 0; 0 0 1;-1 -2 -3];
B=[10;0;0];
C=[1 0 0];
D=0;
'Ttf(s)';
[num,den]=ss2tf(A,B,C,D,1)
'LTI';
Tss=ss(A,B,C,D)
'Polynomial form,Ttf(s)';
Ttf=tf(Tss)
'Factored Form,Tzpk(s)';
Tzpk=zpk(Tss)
pause;


