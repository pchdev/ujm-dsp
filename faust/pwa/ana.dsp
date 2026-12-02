import("stdfaust.lib");

declare author "Ana Meskhi";
// Name of the project: Faust Drum Machine 
// Description of the project: a PDF file will be provided 
// Emulation of the Prophet-3 synthesizer.
// It should be exported as a VST instrument. - No 
// MIDI Notes should be sent from enclosed Max patch
// etc.

// for triggering impulse, UI button
kickTrig     = button("Drum Pads/01 Kick") : ba.impulsify;
snareTrig    = button("Drum Pads/02 Snare") : ba.impulsify;
hatTrig      = button("Drum Pads/03 Hi-Hat") : ba.impulsify;
lowTomTrig   = button("Drum Pads/04 Low Tom") : ba.impulsify;
highTomTrig  = button("Drum Pads/05 High Tom") : ba.impulsify;
crashTrig    = button("Drum Pads/06 Crash Cymbal") : ba.impulsify;

// Kick:
kickEnv = en.ar(0.001, 0.35, kickTrig);
kickPitch = 55 + 110 * en.ar(0.001, 0.08, kickTrig);
kick = os.osc(kickPitch) * kickEnv;

// Snare: 
snareEnv = en.ar(0.001, 0.18, snareTrig);
snareNoise = no.noise : fi.bandpass(2, 1800, 1.2);
snareBody = os.osc(180) * en.ar(0.001, 0.06, snareTrig);
snare = (snareNoise * 0.8 + snareBody * 0.5) * snareEnv;

// Hi-Hat: 
hatEnv = en.ar(0.001, 0.05, hatTrig);
hat = no.noise : fi.highpass(4, 7000) : *(hatEnv * 0.6);


// Toms:
makeTom(trig, baseFreq, pitchDrop, decayTime) = osc * ampEnv
with {
    pitchEnv = en.ar(0.004, 0.08, trig);
    ampEnv   = en.ar(0.004, decayTime, trig);
    freq     = baseFreq + (pitchDrop * pitchEnv);
    osc      = os.osc(freq);
};
lowTom  = makeTom(lowTomTrig,  95,  80, 0.38);
highTom = makeTom(highTomTrig, 165, 110, 0.28);

// Cymbal:
crashEnv = en.ar(0.005, 1.1, crashTrig);
crash    = no.noise : fi.highpass(2, 4500) : *(crashEnv * 0.45);

// dry signal mix 
drySigMix = (kick + snare + hat + lowTom + highTom + crash) * 0.5;

// delay controls 2 secs
delayOn   = checkbox("Delay On");
delayTime = hslider("Delay Time (s)", 0.25, 0.02, 2.0, 0.01);
delayFb = hslider("Delay Feedback", 0.65, 0.0, 0.85, 0.01);
delayMix  = hslider("Delay Mix", 0.35, 0.0, 1.0, 0.01);
maxDelSamples = int(ma.SR * 2.0);
delSamples    = max(1, min(maxDelSamples, int(delayTime * ma.SR)));

// feedback delay loop
echoLine = (+ : de.delay(maxDelSamples, delSamples)) ~ *(delayFb);
delayed  = drySigMix + (echoLine * delayOn * delayMix);

// reverb controls 
reverbOn  = checkbox("Reverb On");
reverbMix = hslider("Reverb Mix", 0.25, 0.0, 1.0, 0.01);

stereoDry = delayed <: _, _;
wetReverb = stereoDry : re.stereo_freeverb(0.7, 0.5, 0.35, 30);

process = (stereoDry : _, _) , (wetReverb : *(reverbOn * reverbMix), *(reverbOn * reverbMix)) :> _, _; // to mix everything 
