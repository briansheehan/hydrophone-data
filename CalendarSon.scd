(
s.waitForBoot({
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

	SynthDef(\sampleSonOld, { |out=0, freq=0, amp, timeScale, dur, t_envGate=1|
		var sig, sig_short, sig_long, env, env2;
		// Envelope times are written in realtime seconds, before timeScale adjustment
		env = EnvGen.kr(
			Env.sine(dur),
			timeScale: timeScale,
			gate:t_envGate
		);
		sig_long = WhiteNoise.ar() * env * amp;
		//sig_short = SinOsc.ar(freq:440) * env * amp;
		sig_short = DC.ar(0.5) * env * amp;
		sig = Select.ar(timeScale > (1/CalendarSon.toSecs(\day)), [sig_short, sig_long]);
		Out.ar(out, sig_short.dup);
		}).add;

	SynthDef(\sampleSon, { |out=0, buf=0, rate=1, amp=1,  timeScale, dur, sampleLength, t_envGate=1|
		var sig = PlayBuf.ar(2, buf, BufRateScale.kr(buf) * rate, loop:1);
		var env = EnvGen.kr(
			Env.linen(attackTime:0, sustainTime:sampleLength, releaseTime:0),
			timeScale: timeScale,
			gate:t_envGate
		);
		buf.poll(trig:1);
		Out.ar(out, sig * amp * env);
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

(
var firstJan, daysBind, samplesBind;

CalendarSon.getSamplePaths("2022_CATA_01_US/2022_CATA_01_US_FILE_LIST.csv".resolveRelative);
#firstJan, daysBind = CalendarSon.makeDaysBind("2022_CATA_01_US_every_day.csv".resolveRelative, 0);
samplesBind = CalendarSon.makeSamplesBind("2022_CATA_01_US.csv".resolveRelative, firstJan);
postln("CalendarSon.samplePaths.size: before adding" + CalendarSon.samplePaths.size);
CalendarSon.bufQueue.add(CalendarSon.samplePaths.first); //dummy  for first rest
100.do {
	CalendarSon.bufQueue.add(Buffer.read(Server.default, CalendarSon.samplePaths.popFirst, action:{|b| postln("Buffer loaded:" + b.path.basename)}));
};
postln("CalendarSon.samplePaths.size: after adding" + CalendarSon.samplePaths.size);
postln("bufQueue.size: after adding" + CalendarSon.bufQueue.size);
c = TempoClock();
b = samplesBind;
)
b.trace.play(c);
CalendarSon.bufQueue[1];

(
b =  Bus.audio(s,1);
c = TempoClock(CalendarSon.toSecs(\day));
#j, d = CalendarSon.makeDaysBind("2022_CATA_01_US_every_day.csv".resolveRelative, b);
d.trace.play(c);
)

(
b = CalendarSon.bufQueue[0];
postln("b.numFrames:" + b.numFrames);
Synth(\sampleSon, [\buf, b]);
)

CalendarSon.samplePaths.pop;
CalendarSon.samplePaths;
(


)

b = Buffer.read(Server.default, CalendarSon.samplePaths[0], action:{|b| postln("Buffer loaded:" + b.path)})
b = CalendarSon.bufQueue.popFirst;

a = [1, 3, 4];
b = LinkedList.newFrom(a);
b.pop;
b;

c.tempo = 1;
c.tempo = CalendarSon.toSecs(\minute);
c.tempo = CalendarSon.toSecs(\minute) * 5;
c.tempo = CalendarSon.toSecs(\minute) * 15;
c.tempo = CalendarSon.toSecs(\minute) * 30;
c.tempo = CalendarSon.toSecs(\minute) * 45;
c.tempo = CalendarSon.toSecs(\hour);
c.tempo = CalendarSon.toSecs(\hour) * 2;
c.tempo = CalendarSon.toSecs(\hour) * 3;
c.tempo = CalendarSon.toSecs(\hour) * 4;
c.tempo = CalendarSon.toSecs(\hour) * 5;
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

(// AI solution to loading buffers for just-in-time playback of a large number of audio files
// 1. List of file paths (can be hundreds of large files)
~paths = [
    Platform.resourceDir +/+ "sounds/a11wlk01.wav",
    Platform.resourceDir +/+ "sounds/a11wlk01-44_1.aiff",
    // Add your paths here...
];

// 2. Setup a rolling queue to hold [currentBuffer, nextBuffer]
~bufQueue = LinkedList.new;

// Pre-load the very first buffer before starting the pattern
~bufQueue.add(Buffer.read(s, ~paths[0]));

// 3. Pattern using Pseq over indices
Pdef(\jitPlayer,
    Pbind(
        \instrument, \playBuf,
        \dur, 2.0, // Make sure \dur is longer than the disk read time!
        \index, Pseq((0 .. ~paths.size - 1), inf),
        \buf, Pfunc { |ev|
            var currentIdx = ev[\index];
            var nextIdx = (currentIdx + 1) % ~paths.size;
            var currentBuf;

            // Load the NEXT file asynchronously so it's ready for the next beat
            ~bufQueue.add(Buffer.read(s, ~paths[nextIdx]));

            // Pop the CURRENT file (which was loaded on the previous step)
            currentBuf = ~bufQueue.popFirst;

            // Free the previous buffer safely after it finishes playing
            SystemClock.sched(ev[\dur] + 0.5, {
                // Optional: add a check or manage a 3-slot queue to avoid freeing early
            });

            currentBuf; // Return the ready buffer to Pbind
        }
    )
).play;
)
