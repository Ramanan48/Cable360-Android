package com.ramanan.cable360;
final class Engine {
 static final double[] S={1.5,2.5,4,6,10,16,25,35,50,70,95,120,150,185,240,300,400,500,630};
 static final double[] A={18,24,32,41,57,76,96,119,144,184,223,259,299,341,403,464,546,620,710};
 static class Result { double size, amps, drop, loss, capacity, neutral, pe; boolean pass; }
 static Result calculate(double kw,double v,double m,double pf,double eff,double der,double limit,boolean three,boolean al,boolean neutral,boolean protectedPe,double manual){
 for(double x:new double[]{kw,v,m,pf,eff,der,limit,manual}) if(!Double.isFinite(x)) throw new IllegalArgumentException("Invalid number");
 if(kw<=0||v<=0||m<0||pf<=0||pf>1||eff<=0||eff>1||der<=0||der>1||limit<=0||limit>100) throw new IllegalArgumentException("Check input ranges");
 double i=1000*kw/(eff*v*pf*(three?Math.sqrt(3):1));
 Result out=new Result();out.amps=i;
 for(int j=0;j<S.length;j++){double s=S[j],r=(al?36.6:22.3)/s,cap=A[j]*(al?.78:1)*der;
 double drop=(three?Math.sqrt(3):2)*i*m/1000*(r*pf+.08*Math.sqrt(1-pf*pf));
 boolean pass=cap>=i&&100*drop/v<=limit;
 if((manual==0&&pass)||manual==s){out.size=s;out.capacity=cap;out.drop=100*drop/v;out.loss=(three?3:2)*i*i*r*m/1e6;out.pass=pass;out.neutral=(!three||neutral)?s:0;double min=Math.max(s<=16?s:s<=35?16:s/2,al?16:protectedPe?2.5:4);for(double p:S)if(p>=min){out.pe=p;break;}return out;}
 }return out;
 }
}