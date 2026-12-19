// !!вроде бы уже не надо include hse/lsn8.scd

// include u_distr_rnd.csd

// include repeat_rnd.csd
// ~makeRepeatRndPattern :: repeat_rnd.scd
// !!посмотреть примеры, если успею ~makeMarkovRepeatPattern :: repeat_rnd.scd
// остальные наверное не успею

(
SynthDef(\continues_player_start_pos__proto, {
	arg
	  buf = 0,

	  out_bus = 0,
	  master_send_lvl_db = 0.0,
	  fx_bus1 = 1000,
	  fx_bus1_send_lvl_db = -96.0,

	  rate = 1.0,
	  loop = 0,
	  // startPos = 0,
	  start_ratio = 0
	;
	var out;

	out = PlayBuf.ar(
		2,
		bufnum: buf,
		rate: rate * BufRateScale.kr(buf),

		// startPos: startPos, // абсолютное значение во фреймах

		startPos: start_ratio * BufFrames.kr(buf),
		loop: loop
	);

	Out.ar(
		fx_bus1,
		dbamp(fx_bus1_send_lvl_db) * out
	);

	Out.ar(
		out_bus,
		dbamp(master_send_lvl_db) * out
	);
}).add;

SynthDef(\player_start_pos__proto, {
	// Добавили gate для управления из Pbind, и startPos
	arg
	  buf = 0,

	  out_bus = 0,
	  master_send_lvl_db = 0.0,
	  fx_bus1 = 1000,
	  fx_bus1_send_lvl_db = -96.0,

	  rate = 1.0,
	  loop = 0,
	  gate = 1,
	  // startPos = 0,
	  start_ratio = 0
	;
	var out, env;

	// !!!
	// без огибающей в паттерне семпл будет играть непрерывно

	// Огибающая Attack-Sustain-Release.
	// При gate=0 она плавно закроется за 0.01 сек (без щелчка) и уничтожит синт (doneAction: 2)
	env = EnvGen.ar(Env.asr(0.005, 1, 0.01), gate, doneAction: 2);

	out = PlayBuf.ar(
		2,
		bufnum: buf,
		rate: rate * BufRateScale.kr(buf),

		// startPos: startPos, // абсолютное значение во фреймах

		startPos: start_ratio * BufFrames.kr(buf)
		loop: loop
	);

	Out.ar(
		fx_bus1,
		dbamp(fx_bus1_send_lvl_db) * out * env // Умножаем звук на огибающую
	);

	Out.ar(
		out_bus,
		dbamp(master_send_lvl_db) * out * env // Умножаем звук на огибающую
	);
}).add;


// BufRd - свободное управление скоростью и направлением воспроизведения
SynthDef(\player_var_speed_proto, {
	arg
	  buf = 0,

	  out_bus = 0,
	  master_send_lvl_db = 0.0,
	  fx_bus1 = 1000,
	  fx_bus1_send_lvl_db = -96.0,

	  begin = 0,
	  end = 1
	;

	var out, trig_rnd, len;
	trig_rnd = Dust.kr(1);
	len = TRand.kr(0.1, 1.0, trig_rnd).poll;
	out = BufRd.ar(
		2,
		buf,
		// LFNoise1.ar(1) * BufFrames.ir(buf) * len
		// Варианты обхода буфера:
		// SinOsc.ar(0.1, 0, 0.5, 0.5) * BufFrames.ir(buf) // последовательное изменение направления

		(1-LFSaw.ar(BufDur.ir(buf).reciprocal)).
		    range(BufFrames.ir(buf) * begin, BufFrames.ir(buf) * end) // Обратное воспроизведение части семпла

	);

	Out.ar(
		fx_bus1,
		dbamp(fx_bus1_send_lvl_db) * out
	);

	Out.ar(
		out_bus,
		dbamp(master_send_lvl_db) * out
	);
}).add;


SynthDef(\gran_contrast__proto, {
	arg
	  buf = 0,

	  out_bus = 0,
	  master_send_lvl_db = 0.0,
	  fx_bus1 = 1000,
	  fx_bus1_send_lvl_db = -96.0
	;

	var trig, rate, out;
	var raw = LFNoise2.kr(0.2).clip2(1);
    var dur = Select.kr(raw > 0, [
        raw.lincurve(-1, 0, 0.005, 0.05, 8),
        raw.lincurve(0, 1, 3, 10, -8)
    ]); // Контрастные длительности - или очень короткие, или длинные
	rate = 1/dur;
	// rate = ((LFNoise2.kr(0.3).exprange(0.01, 50))**(-1));

	trig = Impulse.kr(
		rate.poll
	);

	out = TGrains.ar(
		numChannels: 2,
		trigger: trig,
		bufnum: buf,
		centerPos: BufDur.kr(buf) * LFNoise2.kr(1).range(0.01, 0.99),
		dur: BufDur.kr(buf) * 0.1,
		amp: 1,
	);

	Out.ar(
		fx_bus1,
		dbamp(fx_bus1_send_lvl_db) * out
	);

	Out.ar(
		out_bus,
		dbamp(master_send_lvl_db) * out
	);
}).add;

SynthDef(\gran_contrast_transp__proto, {
	arg
	  buf = 0,

	  out_bus = 0,
	  master_send_lvl_db = 0.0,
	  fx_bus1 = 1000,
	  fx_bus1_send_lvl_db = -96.0,

	  grain_rate = 1,
	  grain_dur_ratio = 0.1,
   	  center_pos_ratio = 0.05
	;

	var trig, rate, out;
	var raw = LFNoise2.kr(0.2).clip2(1);
    var dur = Select.kr(raw > 0, [
        raw.lincurve(-1, 0, 0.005, 0.05, 8),
        raw.lincurve(0, 1, 3, 10, -8)
    ]); // Контрастные длительности - или очень короткие, или длинные
	rate = 1/dur;
	// rate = ((LFNoise2.kr(0.3).exprange(0.01, 50))**(-1));

	trig = Impulse.kr(
		rate.poll
	);

	out = TGrains.ar(
		numChannels: 2,
		trigger: trig,
		bufnum: buf,
		rate: grain_rate,
		centerPos: BufDur.kr(buf) * center_pos_ratio /* LFNoise2.kr(1).range(0.01, 0.99) */,
		dur: BufDur.kr(buf) * grain_dur_ratio,
		amp: 1,
	);

	Out.ar(
		fx_bus1,
		dbamp(fx_bus1_send_lvl_db) * out
	);

	Out.ar(
		out_bus,
		dbamp(master_send_lvl_db) * out
	);
}).add;

// изменение скорости без изменения звуковысоты (time stretch)
SynthDef(\warp__proto, {
	arg
	  buf = 0,

	  out_bus = 0,
	  master_send_lvl_db = 0.0,
	  fx_bus1 = 1000,
	  fx_bus1_send_lvl_db = -96.0,

	  pos = 0.0,
	  pointerSpeed = 0.5
	;
	var out;

    var pointer = LFSaw.ar(pointerSpeed / BufDur.ir(buf)).range(0, 1);
    out = Warp1.ar(1, buf, pointer, freqScale: 1, windowSize: 0.1, overlaps: 8);
	Out.ar(
		fx_bus1,
		dbamp(fx_bus1_send_lvl_db) * out
	);
	Out.ar(
		out_bus,
		Pan2.ar(dbamp(master_send_lvl_db) * out, pos)
	);
}).add;

////// ////////// // // / / // / / / / /
// Другой вариант
// изменение скорости без изменения звуковысоты (time stretch)

SynthDef(\time_stretch__proto, {
	arg
	  buf = 0,

	  out_bus = 0,
	  master_send_lvl_db = 0.0,
	  fx_bus1 = 1000,
	  fx_bus1_send_lvl_db = -96.0,

	  pos = 0.0,

	  pointerSpeed = 0.5
	;

	var out;
	var stretchFactor = 1/pointerSpeed; // 2 = медленнее в 2 раза
    var sig = PlayBuf.ar(1, buf, BufRateScale.kr(buf) / stretchFactor, loop: 1);
    out = PitchShift.ar(sig, pitchRatio: stretchFactor); // Возвращаем высоту

	Out.ar(
		fx_bus1,
		dbamp(fx_bus1_send_lvl_db) * out
	);
	Out.ar(
		out_bus,
		Pan2.ar(dbamp(master_send_lvl_db) * out, pos)
	);
}).add;


////// ////////// // // / / // / / / / /
// Другой вариант
// изменение скорости без изменения звуковысоты (time stretch)
//

// WarpOverlap (из sc3-plugins, библиотека JoshUGens)
// дополнительно запись во временный буфер
// stretch = 30 означает очень сильное замедление


SynthDef(\warpstretch__proto, {
	arg
	  buf = 0,

	  buf4rec = 1000,
	  buf4rec_lvl_db = 0.0,

	  out_bus = 0,
	  master_send_lvl_db = 0.0,
	  fx_bus1 = 1000,
	  fx_bus1_send_lvl_db = -96.0,

	  pos = 0.0,

	  pointerSpeed = 0.5
	;
	var out;
	var stretchFactor = 1/pointerSpeed; // 2 = медленнее в 2 раза
    out = WarpOverlap.ar(1, buf, overlaps: 8, stretch: stretchFactor, windowsize: 6) * 0.3;

	Out.ar(
		fx_bus1,
		dbamp(fx_bus1_send_lvl_db) * out
	);
	Out.ar(
		out_bus,
		Pan2.ar(dbamp(master_send_lvl_db) * out, pos)
	);
	RecordBuf.ar(out, buf4rec, loop: 1, doneAction: 0);
}).add;


SynthDef(\fft_bin_shift_in_stream__proto, {
	arg
	  // buf = 0,
	  in_bus = 1001,

	  out_bus = 0,
	  master_send_lvl_db = 0.0,

	  stretch = 1,
	  shift = 0
	;
    var out, in, chain;

	// stretch = MouseX.kr(-10.1, 10.1);

	// shift = SinOsc.kr(0.5).range(5, 100);
	// shift = LFNoise2.kr(0.5).range(5, 100);
	// shift = MouseY.kr(0, 10).floor;

	// in = PlayBuf.ar(2, buf, BufRateScale.kr(buf), doneAction: 2);
	// Pan2.ar(dbamp(master_send_lvl_db) * out, pos)
	in = In.ar(in_bus);

	chain = FFT(LocalBuf(2048.dup(2), 1), in); // Прямое преобразование Фурье
	chain = PV_BinShift(chain, stretch: stretch, shift: shift);
    out = IFFT(chain); // Обратный FFT

	// out = Compander.ar(out, out, 0.1, 3.5, 0.3);

	Out.ar(
		out_bus,
		dbamp(master_send_lvl_db) * out
	);
}).add;

SynthDef(\fft_mag_shift_in_stream__proto, {
	arg
	  // buf = 0,
	  in_bus = 1001,

	  out_bus = 0,
	  master_send_lvl_db = 0.0,

	  stretch = 1,
	  shift = 0
	;
    var out, in, chain;

	// in = PlayBuf.ar(2, buf, BufRateScale.kr(buf), doneAction: 2);
	// in = SinOsc.ar();
	in = In.ar(in_bus);

	// stretch = MouseX.kr(-10.1, 10.1);
	// shift = MouseY.kr(-10, 10, warp: 0.3).floor;


    chain = FFT(LocalBuf(2048.dup(2), 1), in);

	chain = PV_MagShift(chain, stretch, shift);
	out = IFFT(chain); // Обратный FFT

	Out.ar(
		out_bus,
		dbamp(master_send_lvl_db) * out
	);

}).add;


SynthDef(\fft_mul_in_stream__proto, {
	arg
	  in_bus1 = 1001,
	  in_bus2 = 1002,

	  buf4rec = 1000,

	  out_bus = 0,
	  master_send_lvl_db = 0.0
	;
    var out, in1, chain1, in2, chain2;

	in1 = In.ar(in_bus1);
	in2 = In.ar(in_bus2);

    chain1 = FFT(LocalBuf(2048.dup(2), 1), in1);
	chain2 = FFT(LocalBuf(2048.dup(2), 1), in2);

	// magic there ...
	chain1 = PV_Mul(chain1, chain2); // full complex mult

	// Обратный FFT
	out = IFFT(chain1);
	// out = IFFT(chain2);

	Out.ar(
		out_bus,
		dbamp(master_send_lvl_db) * out
	);
	// RecordBuf.ar(out, buf4rec, loop: 1, doneAction: 0);
}).add;

)


/////////////////////////////////////////
//

// part 2

           // /  / /= / =/=/     / q/ =   7 9
//  // / / / //        / / /  / /y/ / 9/0 0- -/ FFFFFFTTTT

(
SynthDef(\fx_fft_scramble_proto, {
	arg buf = 0, out_bus = 0, master_send_lvl_db = 0.0, stretch = 1, shift = 0, in_bus = 100;
    var out, in, chain;

	in = In.ar(in_bus, 1);

    chain = FFT(LocalBuf(2048.dup(2), 1), in); // Прямое преобразование Фурье
	chain = PV_BinScramble(chain, MouseX.kr, 0.1, MouseY.kr > 0.5 );
    out = IFFT(chain); // Обратный FFT

	Out.ar(out_bus, dbamp(master_send_lvl_db) * out);
}).add;


SynthDef(\fx_fft_conformal_proto, {
	arg buf = 0, out_bus = 0, master_send_lvl_db = 0.0, stretch = 1, shift = 0, in_bus = 100;
    var out, in, chain;

	in = In.ar(in_bus, 1);

    chain = FFT(LocalBuf(2048.dup(2), 1), in); // Прямое преобразование Фурье

	chain = PV_ConformalMap(chain, MouseX.kr(0.01,2.0, 'exponential'), MouseY.kr(0.01,10.0, 'exponential'));

	out = IFFT(chain); // Обратный FFT

	Out.ar(out_bus, dbamp(master_send_lvl_db) * out);
}).add;



SynthDef(\fft_mag_freeze_in_stream__proto, {
	arg
	  in_bus1 = 1001,
	  in_bus2 = 1002,

	  buf4rec = 1000,

	  out_bus = 0,
	  master_send_lvl_db = 0.0
	;
    var out, in1, chain1, in2, chain2;

	in1 = In.ar(in_bus1);
	in2 = In.ar(in_bus2);

    chain1 = FFT(LocalBuf(2048.dup(2), 1), in1);
	chain2 = FFT(LocalBuf(2048.dup(2), 1), in2);

	// magic there ...
	// chain1 = PV_Mul(chain1, chain2); // full complex mult
	chain1 = PV_MagFreeze(chain1, MouseY.kr > 0.5);

	// Обратный FFT
	out = IFFT(chain1);
	// out = IFFT(chain2);

	Out.ar(
		out_bus,
		dbamp(master_send_lvl_db) * out
	);
	// RecordBuf.ar(out, buf4rec, loop: 1, doneAction: 0);
}).add;


/////////// test -----------////////////////////

SynthDef(\fft_test_in_stream__proto, {
	arg
	  in_bus1 = 1001,
	  in_bus2 = 1002,

	  buf4rec = 1000,

	  out_bus = 0,
	  master_send_lvl_db = 0.0
	;
    var out, in1, chain1, in2, chain2;

	in1 = In.ar(in_bus1);
	in2 = In.ar(in_bus2);

    chain1 = FFT(LocalBuf(2048.dup(2), 1), in1);
	chain2 = FFT(LocalBuf(2048.dup(2), 1), in2);

	// magic there ...

	// chain1 = PV_Diffuser(chain1, MouseY.kr > 0.5);

	// chain1 = PV_MagMul(chain2, chain1);

	// chain1 = PV_CopyPhase(chain1, chain2);

	chain1 = PV_MagFreeze(chain1, MouseY.kr > 0.5);

	/*
PV_JensenAndersen
PV_LocalMax
PV_MagAbove
PV_MagBelow
PV_MagSmear
PV_PhaseShift
PV_RandComb
PV_RandWipe
PV_RectComb

Convolution
PartConv
    */

	// chain1 = PV_MagSmear(chain1, MouseX.kr(0, 100));

	// Обратный FFT
	out = IFFT(chain1);
	// out = IFFT(chain2);

	Out.ar(
		out_bus,
		dbamp(master_send_lvl_db) * out
	);
	// RecordBuf.ar(out, buf4rec, loop: 1, doneAction: 0);
}).add;
)

/*
(
{
    var in, chain, v;
    in = PlayBuf.ar(1, c, BufRateScale.kr(c), loop: 1);
    chain = FFT(LocalBuf(1024), in);
​
    chain = chain.pvcalc(1024, {|mags, phases|
//////// Try uncommenting each of these lines in turn and re-running the synth:
        [mags * {1.5.rand}.dup(mags.size), phases + {pi.rand}.dup(phases.size)]; // Arbitrary filter, arbitrary phase shift
        //[mags.reverse, phases.reverse]; // Upside-down!
        //[mags.differentiate, phases.differentiate]; // Differentiate along frequency axis
        //[mags[30..] ++ mags[..30], phases[30..] ++ phases[..30]]; // ".rotate" doesn't work directly, but this is equivalent
    }, frombin: 0, tobin: 250, zeroothers: 0);
​
    0.5 * IFFT(chain).dup
}.play
)
*/

(
~buf_artobjekt1 = Buffer.read(s, "D:/audio/samples/vocal/artobjekt.v2/artobjekt.v2 (We were in a gloom Arthab...) v1_voc_001.wav");


~buf_artobjekt6 = Buffer.read(s, "D:/audio/samples/vocal/artobjekt.v2/2_artobjekt.v2 (We were in a gloom Arthab...) v2_(Vocals)_006.wav");

~buf_artobjekt2_1 = Buffer.read(s, "D:/audio/samples/vocal/artobjekt.v2/2_artobjekt.v2 (We were in a gloom Arthab...) v2_(Vocals)_001.wav");

~buf_anna = Buffer.read(s, "D:/audio/samples/vocal/3anna_livia__germogen__freettscom.mp3");

~buf_market = Buffer.read(s, "D:/audio/samples/field/333650__susiq12__street_market_3.aiff");


~buf_zavtrak = Buffer.read(s, "D:/audio/samples/field/zavtrak_STE-003.wav");


~buf_lyra8_1 = Buffer.read(s, "C:/home/Admin/audio/lyra8_1.wav");


~buf_kedy = Buffer.read(s, "D:/audio/music/chernenko/oii/Media/15-REC kedy-261009_1844.wav");


~buf_bell_tree = Buffer.read(s, "D:/audio/samples/90s-sample-cds/(SN-R8-01) Contemporary Percussion/R-8bell tree.wav");


~buf_guiro_long = Buffer.read(s, "D:/audio/samples/90s-sample-cds/(SN-R8-01) Contemporary Percussion/R-8guiro long.wav");


~buf_ciecieblachy = Buffer.read(s, "D:/audio/samples/field/79583__miastodzwiekow__080909ciecieblachy.mp3");

~buf_snow_walk = Buffer.read(s, "D:/audio/samples/field/410236__silentseason__walking-in-snow.wav");

///////////////////////////////////////////////
// one channel

~buf_artobjekt1_mono = Buffer.readChannel(s, "D:/audio/samples/vocal/artobjekt.v2/artobjekt.v2 (We were in a gloom Arthab...) v1_voc_001.wav", channels: [0]);

~buf_artobjekt6_mono = Buffer.readChannel(s, "D:/audio/samples/vocal/artobjekt.v2/2_artobjekt.v2 (We were in a gloom Arthab...) v2_(Vocals)_006.wav", channels: [0]);

~buf_artobjekt2_1_mono = Buffer.readChannel(s, "D:/audio/samples/vocal/artobjekt.v2/2_artobjekt.v2 (We were in a gloom Arthab...) v2_(Vocals)_001.wav", channels: [0]);

~buf_anna_mono = Buffer.readChannel(s, "D:/audio/samples/vocal/3anna_livia__germogen__freettscom.mp3", channels: [0]);

~buf_market_mono = Buffer.readChannel(s, "D:/audio/samples/field/333650__susiq12__street_market_3.aiff", channels: [0]);

~buf_zavtrak =
Buffer.readChannel(s, "D:/audio/samples/field/zavtrak_STE-003.wav", channels: [0]);

~buf_snow_walk_mono = Buffer.readChannel(s, "D:/audio/samples/field/410236__silentseason__walking-in-snow.wav", channels: [0]);
)

(
~bin_shift_send1 = Bus.audio(s, 2);
~bin_mag_shift_send1 = Bus.audio(s, 2);
~bin_mul_send1 = Bus.audio(s, 2);
~bin_mul_send2 = Bus.audio(s, 2);
~fft_scrambler_send1 = Bus.audio(s, 2);
~fft_conformal_send1 = Bus.audio(s, 2);
~fft_mag_freeze_send1 = Bus.audio(s, 2);
~fft_randbins_in_send1 = Bus.audio(s, 2);
)

// ~gran_contrast1 = Synth(\gran_contrast__proto, args: [\buf, ~buf_zavtrak]);
// ~gran_contrast1.free;

// ~buf_artobjekt1.play;

///////////////////////////  /////////==// /=   /==/=/=/==
//
//          repeat_rnd
//
//

(
Pbindef(\grain_repeat_pntr__seq).clear;

Pbindef(
	\grain_repeat_pntr__seq,
    \scale, Scale.minor,
    \degree, ~makeRepeatRndPattern.(
		[0,   2,   4,   7,   9],
		[0.4, 0.1, 0.1, 0.3, 0.1]
	),

	\instrument, \player_start_pos__proto,
	\buf, ~buf_artobjekt6,
    \dur, ~makeRepeatRndPattern.(
		[0.05, 0.1, 0.5, 2, 4, 6, 8, 12],
		[100,  80,  60,  3, 2, 5, 6, 7].normalizeSum
	),
	\legato, Pif(
		Pkey(\dur) > 0.5,
		Prand((1..12), inf) / 10,
		Prand((8..20), inf) / 10,
	),
	\start_ratio, Prand((0, 0.1..1.0), inf),
	\out_bus, 2,
).play;
)

(
Pbindef(
	\grain_repeat_pntr__seq,
	\buf, ~buf_artobjekt6,
)
)

(
Pbindef(
	\grain_repeat_pntr__seq,
	\buf, ~buf_artobjekt2_1,
)
)

(
Pbindef(
	\grain_repeat_pntr__seq,
	\buf, ~buf_anna,
)
)

(
Pbindef(
	\grain_repeat_pntr__seq,
	\buf, ~buf_artobjekt1,
)
)


Pbindef(\grain_repeat_pntr__seq).stop;



///===============================================
samples_shift.scd


///===============================================
samples_contrast_long_chunks.scd


// /- -- -, -,--,- --,-,--,-,-,--,--,-d-,-d,-d,-
samples_var_speed.scd


// --  =-    2 2 = = = = =- =w--=   = = = =
samples_fft_var.scd


//
samples_fft_conv.scd



////////////////////////////////////////////////
//
//


/*

Альтернатива: Фиксированный размер кусочков (без legato)

Если ты не хочешь зависеть от legato, а хочешь задавать точную длительность кусочка в секундах, можно использовать невозобновляемую огибающую (например, Env.linen). В этом случае gate не нужен, а синт сам закроется через указанное время sustain:


// Вариант SynthDef с жесткой длиной
SynthDef(\player_start_pos__fixed, {
	arg buf = 0, out_bus = 0, rate = 1.0, startPos = 0, sustain = 0.1;
	var out, env;

	// Синт сам завершится через время sustain
	env = EnvGen.ar(Env.linen(0.005, sustain, 0.01), doneAction: 2);

	out = PlayBuf.ar(2, buf, rate * BufRateScale.kr(buf), startPos: startPos);
	Out.ar(out_bus, out * env);
}).add;

// В Pbindef это будет управляться ключом \sustain:
// \sustain, 0.15 // играть ровно 150 миллисекунд

*/


// ~buf1.play;


////////////////////////////////////////////////

-------------------------------------------------
изменение звуковысоты без изменения скорости
PitchShift.ar(sig, pitchRatio: stretchFactor)


-------------------------------------------------


/*
~warpstretch1 = Synth(\warpstretch__proto, args: [\buf, ~buf1, \out_bus, ~master_send, \pointerSpeed, 0.25]);
~warpstretch1.free;

~warpstretch2 = Synth(\warpstretch__proto, args: [\buf, ~buf5_rock_breakbeat, \out_bus, ~master_send, \pointerSpeed, 2]);
~warpstretch2.free;
*/





//////////////////////////////////
//  fft mul




/*
Спектральный подход: фазовый вокодер (PV_RecordBuf / PV_PlayBuf)
Это метод из мира анализа-синтеза. Он даёт более «гладкий», но иногда «металлический» или «размытый» звук, особенно на резких транзиентах. Идея в том, чтобы записать спектральные кадры звука в буфер, а затем проигрывать их с другой скоростью.

PV_RecordBuf: записывает FFT-цепочку в большой буфер в виде последовательности спектральных кадров.

PV_PlayBuf: проигрывает эти записанные кадры с произвольной скоростью, независимо от высоты тона.

Этот подход требует, чтобы весь звук был предварительно проанализирован и записан в буфер, поэтому он не подходит для реального времени «на лету» с живым входом (без дополнительной задержки).
*/

/*
Сторонние плагины: RubberBand и другие
Для максимального качества и гибкости стоит обратить внимание на плагины, использующие специализированные алгоритмы.

RubberBandStretcher / RubberBandPS (из библиотеки flexplugins): это обёртки над известной библиотекой RubberBand, которые обеспечивают очень качественный тайм-стретчинг и питч-шифтинг с сохранением формант.

PV_PlayBufStretch: ещё один плагин для фазового вокодера, специально заточенный под тайм-стретчинг с опциональными алгоритмами фазовой блокировки для лучшего качества.
*/


