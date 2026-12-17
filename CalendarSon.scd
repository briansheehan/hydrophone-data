(
s.waitForBoot({
/*		SynthDef(\daySon, { |out=0, in=0, amp, day_of_week, timeScale|
		var osc, dayEnv, sunEnv, sig, secsInDay;
		secsInDay = CalendarSon.toSecs(\day);
		sunEnv = In.ar(in);
		osc = SinOsc.ar((40 + day_of_week).midicps);
		dayEnv = amp * EnvGen.ar(
			Env.linen(attackTime:secsInDay*0.1, sustainTime:secsInDay*0.8, releaseTime:secsInDay*0.1),
			timeScale: timeScale,
			doneAction: Done.freeSelf);
		sig = osc * (sunEnv + dayEnv);
		Out.ar(out, sig.dup);
	}).add;

	SynthDef(\sunSon, { |out=0, freq=880, amp, timeScale, daylight, seconds_to_noon|
		var env, sig;
		// Envelope times are written in realtime seconds, before timeScale adjustment
		env = EnvGen.ar(
			Env(levels:[0,1,0], times:[seconds_to_noon, daylight-seconds_to_noon]),
			//Env.linen(attackTime:seconds_to_noon, sustainTime:daylight*0.2, releaseTime:daylight*0.4),
			timeScale: timeScale,
			doneAction: Done.freeSelf
		);
		Out.ar(out, env*amp);
	}).add;

	SynthDef(\sampleSon, { |out=0, freq=440, amp=0.3, timeScale, sampleLength|
		var sig, sig_short, sig_long, env, env2;
		// Envelope times are written in realtime seconds, before timeScale adjustment
		env = EnvGen.kr(
			Env.perc(0.3*sampleLength, 0.7*sampleLength),
			timeScale: timeScale,
			doneAction: Done.freeSelf
		);
		sig_long = WhiteNoise.ar() * env * amp;
		//sig_short = SinOsc.ar(freq:440);
		sig_short = Impulse.ar(freq:0) * amp;
		sig = Select.ar(timeScale > (1/CalendarSon.toSecs(\week)), [sig_short, sig_long]);
		Out.ar(out, sig.dup);
	}).add;*/

	SynthDef(\daySon, { |out=0, in=0, amp, day_of_week, timeScale, dur, t_envGate=1|
		var osc, dayEnv, sunEnv, sig, secsInDay;
		//secsInDay = CalendarSon.toSecs(\day);
		sunEnv = In.ar(in);
		osc = SinOsc.ar((40 + day_of_week).midicps);
		dayEnv = EnvGen.ar(
			Env.linen(attackTime:dur*0.1, sustainTime:dur*0.8, releaseTime:dur*0.1),
			timeScale: timeScale,
			gate:t_envGate
		);
		sig = osc * (sunEnv + (amp*dayEnv));
		Out.ar(out, sig.dup);
	}).add;

	SynthDef(\sunSon, { |out=0, freq=880, amp, timeScale, daylight, seconds_to_noon, t_envGate=1|
		var env, sig;
		// Envelope times are written in realtime seconds, before timeScale adjustment
		env = EnvGen.ar(
			Env(levels:[0,1,0], times:[seconds_to_noon, daylight-seconds_to_noon]),
			//Env.linen(attackTime:seconds_to_noon, sustainTime:daylight*0.2, releaseTime:daylight*0.4),
			timeScale: timeScale,
			gate:t_envGate
		);
		Out.ar(out, amp*env);
	}).add;

	SynthDef(\sampleSon, { |out=0, t_freq=0, amp, timeScale, dur, t_envGate=1|
		var sig, sig_short, sig_long, env, env2;
		// Envelope times are written in realtime seconds, before timeScale adjustment
		env = EnvGen.kr(
			Env.perc(0.3*dur, 0.7*dur),
			timeScale: timeScale,
			gate:t_envGate
		);
		sig_long = WhiteNoise.ar() * env * amp;
		//sig_short = SinOsc.ar(freq:440) * env * amp;
		sig_short = DC.ar(0.5) * env * amp;
		sig = Select.ar(timeScale > (1/CalendarSon.toSecs(\day)), [sig_short, sig_long]);
		Out.ar(out, sig_short.dup);
		}).add;
});
)

(
var sunBus, keys, sunrises, firstJan, samplesBind, daysBind, sunrisesSeq, sunrisesBind, secsToFirstSunrise, restToFirstSunrise;

sunBus = Bus.audio(s,1);
#firstJan, daysBind = CalendarSon.makeDaysBind("2022_CATA_01_US_every_day.csv".resolveRelative, sunBus);
samplesBind = CalendarSon.makeSamplesBind("2022_CATA_01_US.csv".resolveRelative, firstJan);
sunrisesBind = CalendarSon.makeSunrisesBind("McCoy_sunrise_sunset_2022.csv".resolveRelative, firstJan, sunBus);


c = TempoClock(CalendarSon.toSecs(\day));
//sunrisesBind.play(c);
~combined = Pfset(
	{
		//~sunBus = sunBus;
		"Started at %\n".postf(c.beats);
	},
	Ppar([daysBind, samplesBind, sunrisesBind], repeats:10),
	{
		"Finished at %\n".postf(c.beats);
		sunBus.free;
});
~combined.play(c);
)

Event.default[\parent];
Event.parentEvents.default[\play].def.sourceCode;

(
b =  Bus.audio(s,1);
c = TempoClock(CalendarSon.toSecs(\day));
#j, d = CalendarSon.makeDaysBind("2022_CATA_01_US_every_day.csv".resolveRelative, b);
d.trace.play(c);
)


c.tempo = 1;
c.tempo = CalendarSon.toSecs(\minute);
c.tempo = CalendarSon.toSecs(\minute) * 15;
c.tempo = CalendarSon.toSecs(\minute) * 30;
c.tempo = CalendarSon.toSecs(\minute) * 45;
c.tempo = CalendarSon.toSecs(\hour);
c.tempo = CalendarSon.toSecs(\hour) * 2;
c.tempo = CalendarSon.toSecs(\hour) * 6;
c.tempo = CalendarSon.toSecs(\hour) * 12;
c.tempo = CalendarSon.toSecs(\day);
c.tempo = CalendarSon.toSecs(\day) * 2;
c.tempo = CalendarSon.toSecs(\day) * 3;
c.tempo = CalendarSon.toSecs(\day) * 4;
c.tempo = CalendarSon.toSecs(\week);
c.tempo = CalendarSon.toSecs(\fortnight);
c.tempo = CalendarSon.toSecs(\fortnight)*2;
c.tempo = CalendarSon.toSecs(\year)/4;
c.tempo = CalendarSon.toSecs(\year)/2;

~combined.stop;

