shader_type sky;
uniform sampler2D clouds : filter_linear_mipmap, repeat_enable;
uniform vec3 solar;
uniform float clock_phase;
float scatter(vec3 p){
 p=fract(p*vec3(.1031,.11369,.13787));
 p+=dot(p,p.yzx+19.19);
 return fract((p.x+p.y)*p.z);
}
void sky(){
 vec3 ray=EYEDIR;
 float day=smoothstep(-.19,.25,solar.y);
 float dusk=1.-smoothstep(.0,.32,abs(solar.y));
 float horizon=exp(-5.*abs(ray.y));
 vec2 plane=ray.xz/(max(ray.y,0.)+.15)*.12;
 plane.x+=.12*sin(clock_phase);
 float f=texture(clouds,plane).r*.65+texture(clouds,plane*2.43+.4).r*.25+texture(clouds,plane*5.13).r*.10;
 float cover=smoothstep(.47,.59,f)*smoothstep(.0,.08,ray.y);
 vec3 blue=mix(vec3(.99,.78,.62),vec3(.26,.65,.99),smoothstep(.0,.31,ray.y));
 blue=mix(blue,vec3(.045,.15,.55),smoothstep(.24,.94,ray.y));
 vec3 vapor=mix(vec3(.68,.72,.95),vec3(1.,.98,.93),smoothstep(.5,.65,f));
 vec3 base=mix(blue,vapor*mix(vec3(1.),vec3(1.,.69,.55),dusk),cover);
 vec3 night=vec3(.017,.024,.094)+base*vec3(.092,.105,.19)+horizon*vec3(.12,.095,.17);
 vec3 col=mix(night,base,day);
 float facing=max(0.,dot(ray,solar));
 col=mix(col,vec3(.99,.31,.15)+vec3(.12,.24,.14)*facing,dusk*horizon*(.4+.55*facing));
 col+=vec3(.32,.08,.105)*dusk*exp(-2.*abs(ray.y));
 vec3 grid=ray*145.;
 float seed=scatter(floor(grid));
 float star=(1.-smoothstep(.04,.27,length(fract(grid)-.5)))*step(.924,seed);
 col+=vec3(.84,.9,1.)*star*(1.-cover)*(.78+.22*sin(seed*400.+clock_phase*680.))*(1.-day)*smoothstep(.03,.32,ray.y);
 float s=length(ray-solar);
 float m=length(ray+solar);
 float fade=smoothstep(-.02,.024,ray.y);
 col+=fade*vec3(1.,.61,.24)*(.46*exp(-5.*s)+.66*exp(-21.*s));
 col=mix(col,vec3(1.,.97,.78),fade*(1.-smoothstep(.043,.047,s)));
 col+=fade*vec3(.32,.52,1.)*(.25*exp(-5.*m)+.42*exp(-19.*m));
 vec2 uv=(ray+solar).xy/.053;
 float craters=.13*(1.-smoothstep(.12,.31,length(uv-vec2(.18,.37))))+.1*(1.-smoothstep(.18,.41,length(uv+vec2(.41,.19))));
 col=mix(col,vec3(.89,.94,1.)-vec3(craters+.14*pow(min(1.,m/.053),4.)),fade*(1.-smoothstep(.05,.053,m)));
 float value=dot(col,vec3(.2126,.7152,.0722));
 COLOR=mix(mix(col,vec3(value),.32),vec3(.62,.69,.79),.07*day);
}
