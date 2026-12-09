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

		startPos: start_ratio * BufFrames.kr(buf)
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

	stretch = MouseX.kr(-10.1, 10.1);

	// shift = SinOsc.kr(0.5).range(5, 100);
	// shift = LFNoise2.kr(0.5).range(5, 100);
	shift = MouseY.kr(0, 10).floor;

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

)

(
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
	// chain1 = PV_Mul(chain1, chain2); // full complex mult

	// chain1 = PV_Diffuser(chain1, MouseY.kr > 0.5);

	// chain1 = PV_MagMul(chain2, chain1);

	// chain1 = PV_CopyPhase(chain1, chain2);

	// chain1 = PV_MagFreeze(chain1, MouseY.kr > 0.5);

	chain1 = PV_MagSmear(chain1, MouseX.kr(0, 100));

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

(
~buf_artobjekt1 = Buffer.read(s, "D:/audio/samples/vocal/artobjekt.v2/artobjekt.v2 (We were in a gloom Arthab...) v1_voc_001.wav");


~buf_artobjekt6 = Buffer.read(s, "D:/audio/samples/vocal/artobjekt.v2/2_artobjekt.v2 (We were in a gloom Arthab...) v2_(Vocals)_006.wav");

~buf_artobjekt2_1 = Buffer.read(s, "D:/audio/samples/vocal/artobjekt.v2/2_artobjekt.v2 (We were in a gloom Arthab...) v2_(Vocals)_001.wav");

~buf_anna = Buffer.read(s, "D:/audio/samples/vocal/3anna_livia__germogen__freettscom.mp3");

~buf_market = Buffer.read(s, "D:/audio/samples/field/333650__susiq12__street_market_3.aiff");


~buf_zavtrak = Buffer.read(s, "D:/audio/samples/field/zavtrak_STE-003.wav");


~buf_lyra8_1 = Buffer.read(s, "C:/home/Admin/audio/lyra8_1.wav");


~buf_kedy = Buffer.read(s, "D:/audio/music/chernenko/oii/Media/15-REC kedy-261009_1844.wav");



///////////////////////////////////////////////
// one channel

~buf_artobjekt1_mono = Buffer.readChannel(s, "D:/audio/samples/vocal/artobjekt.v2/artobjekt.v2 (We were in a gloom Arthab...) v1_voc_001.wav", channels: [0]);

~buf_artobjekt6_mono = Buffer.readChannel(s, "D:/audio/samples/vocal/artobjekt.v2/2_artobjekt.v2 (We were in a gloom Arthab...) v2_(Vocals)_006.wav", channels: [0]);

~buf_artobjekt2_1_mono = Buffer.readChannel(s, "D:/audio/samples/vocal/artobjekt.v2/2_artobjekt.v2 (We were in a gloom Arthab...) v2_(Vocals)_001.wav", channels: [0]);

~buf_anna_mono = Buffer.readChannel(s, "D:/audio/samples/vocal/3anna_livia__germogen__freettscom.mp3", channels: [0]);

~buf_market_mono = Buffer.readChannel(s, "D:/audio/samples/field/333650__susiq12__street_market_3.aiff", channels: [0]);

~buf_zavtrak =
Buffer.readChannel(s, "D:/audio/samples/field/zavtrak_STE-003.wav", channels: [0]);
)

(
~bin_shift_send1 = Bus.audio(s, 2);
~bin_mag_shift_send1 = Bus.audio(s, 2);
~bin_mul_send1 = Bus.audio(s, 2);
~bin_mul_send2 = Bus.audio(s, 2);
)

// ~gran_contrast1 = Synth(\gran_contrast__proto, args: [\buf, ~buf_zavtrak]);
// ~gran_contrast1.free;

// ~buf_artobjekt1.play;

(
Pbindef(\player_start_pos__seq1).clear;

Pbindef(
	\player_start_pos__seq1,
	\instrument, \player_start_pos__proto,
	\buf, ~buf_artobjekt1,
	\dur, 2,
	\legato, 0.05, // Теперь синт будет звучать ровно 0.1 секунды (2 * 0.05)

	// Опционально: прыгаем по сэмплу (например, стартуем с 44100-го фрейма ~ 1-я секунда)
	// \startPos, 0
	\start_ratio, Prand((0, 0.1..1.0), inf),
).play;
)


// мало гранулятора
// а длинные очень часто
// как еще  раздвинуть  и выдавать длинные серии ????
(
Pbindef(
	\player_start_pos__seq1,
	\dur, StreamClutch(
		Pfunc({
			// (~uQuadraticMiddleCtrl.(1, 1000).floor) / 100
			// ((~uQuadraticMiddleCtrl.(1, 700).floor) / 100)**1.05
			~three_regions.([10, 2, 5])
		}),
		{ 0.5.coin }
	),
	\legato, Pif(
		Pkey(\dur) > 0.5,
		Prand((1..12), inf) / 10,
		Prand((8..20), inf) / 10,
	),
)
)


(
Pbindef(
	\player_start_pos__seq1,
	\dur, StreamClutch(
		Pfunc({
			// (~uQuadraticMiddleCtrl.(1, 1000).floor) / 100
			// ((~uQuadraticMiddleCtrl.(1, 700).floor) / 100)**1.05
			~three_regions.([20, 1, 4])
		}),
		{ 0.5.coin }
	).trace,
)
)

(
Pbindef(
	\player_start_pos__seq1,
	\buf, ~buf_artobjekt6,
)
)

(
Pbindef(
	\player_start_pos__seq1,
	\buf, ~buf_artobjekt2_1,
)
)

(
Pbindef(
	\player_start_pos__seq1,
	\buf, ~buf_anna,
)
)

(
Pbindef(
	\player_start_pos__seq1,
	\buf, ~buf_artobjekt1,
)
)

////////////////////////////////////////////////

(
Pbindef(\player_start_pos__seq2).clear;

Pbindef(
	\player_start_pos__seq2,
	\instrument, \player_start_pos__proto,
	\buf, ~buf_market,
	\dur, StreamClutch(
		Pfunc({
			// (~uQuadraticMiddleCtrl.(1, 1000).floor) / 100
			// ((~uQuadraticMiddleCtrl.(1, 700).floor) / 100)**1.05
			~three_regions.([10, 2, 5])
		}),
		{ 0.5.coin }
	),
	\legato, Pif(
		Pkey(\dur) > 0.5,
		Prand((1..12), inf) / 10,
		Prand((8..20), inf) / 10,
	),
	\start_ratio, Prand((0, 0.1..1.0), inf),
).play;
)


(
Pbindef(
	\player_start_pos__seq2,
	\buf, ~buf_zavtrak,
)
)

(
Pbindef(
	\player_start_pos__seq2,
	\buf, ~buf_artobjekt2_1,
)
)



Pbindef(\player_start_pos__seq1).stop;
Pbindef(\player_start_pos__seq2).stop;


///////////////////////////////////
// FFT shift

(
~fft_bin_shift_in_stream1 = Synth(\fft_bin_shift_in_stream__proto, args: [\in_bus, ~bin_shift_send1]);

Pbindef(\player_start_pos_2fft__seq3).clear;

Pbindef(
	\player_start_pos_2fft__seq3,
	\instrument, \player_start_pos__proto,
	\buf, ~buf_artobjekt2_1,
	\dur, StreamClutch(
		Pfunc({
			// (~uQuadraticMiddleCtrl.(1, 1000).floor) / 100
			// ((~uQuadraticMiddleCtrl.(1, 700).floor) / 100)**1.05
			~three_regions.([10, 2, 5])
		}),
		{ 0.5.coin }
	),
	\legato, Pif(
		Pkey(\dur) > 0.5,
		Prand((1..12), inf) / 10,
		Prand((8..20), inf) / 10,
	),
	\start_ratio, Prand((0, 0.1..1.0), inf),
	\fx_bus1, ~bin_shift_send1,
	\master_send_lvl_db, -96,
	\fx_bus1_send_lvl_db, -3,
).play;
)



(
Pbindef(
	\player_start_pos_2fft__seq3,
	//\fx_bus1_send_lvl_db, -3,
	\master_send_lvl_db, -9,
)
)

(
Pbindef(
	\player_start_pos_2fft__seq3,
	\buf, ~buf_zavtrak,
)
)

(
Pbindef(
	\player_start_pos_2fft__seq3,
	\buf, ~buf_artobjekt2_1,
)
)

(
Pbindef(\player_start_pos_2fft__seq3).stop;
~fft_bin_shift_in_stream1.free;
)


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


////////////////////////////////// // // / /
//
//  FFT Mag shift
//
//


(
~fft_mag_shift_in_stream1 = Synth(\fft_mag_shift_in_stream__proto, args: [\in_bus, ~bin_mag_shift_send1]);

Pbindef(\fft_mag_shift_in_stream__seq1).clear;

Pbindef(
	\fft_mag_shift_in_stream__seq1,
	/*
    \scale, Scale.minor,
    \degree, ~makeRepeatRndPattern.(
		[0,   2,   4,   7,   9],
		[0.4, 0.1, 0.1, 0.3, 0.1]
	),
    */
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
	\fx_bus1, ~bin_mag_shift_send1,
	\master_send_lvl_db, -96,
	\fx_bus1_send_lvl_db, -3,
).play;
)

~fft_mag_shift_in_stream1.set(\stretch, 0.3);
~fft_mag_shift_in_stream1.set(\shift, -20);


~fft_mag_shift__stretch_ctrl = Bus.control(s, 1);
~fft_mag_shift__stretch_ctrl.set(0.3);
~fft_mag_shift_in_stream1.set(\stretch, ~fft_mag_shift__stretch_ctrl.asMap);


~fft_mag_shift__shift_ctrl = Bus.control(s, 1);
~fft_mag_shift__shift_ctrl.set(-10);
~fft_mag_shift_in_stream1.set(\shift, ~fft_mag_shift__shift_ctrl.asMap);


~fft_mag_shift__stretch_lfo = { LFNoise2.kr(0.1).exprange(0.1, 5) }.play(outbus: ~fft_mag_shift__stretch_ctrl);
~fft_mag_shift__stretch_lfo.free;

(
Pbindef(
	\fft_mag_shift_in_stream__seq1,
	//\fx_bus1_send_lvl_db, -3,
	\master_send_lvl_db, -24,
)
)

(
Pbindef(
	\fft_mag_shift_in_stream__seq1,
	\buf, ~buf_artobjekt6,
)
)

(
Pbindef(
	\fft_mag_shift_in_stream__seq1,
	\buf, ~buf_artobjekt2_1,
)
)

(
Pbindef(
	\fft_mag_shift_in_stream__seq1,
	\buf, ~buf_anna,
)
)

(
Pbindef(
	\fft_mag_shift_in_stream__seq1,
	\buf, ~buf_artobjekt1,
)
)

(
Pbindef(\fft_mag_shift_in_stream__seq1).stop;
~fft_mag_shift_in_stream1.free;
~fft_mag_shift__stretch_lfo.free;
)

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

(
~player_var_speed = Synth(\player_var_speed_proto, [
	\buf, ~buf_artobjekt1,
	\out_bus, 0, // ~master_send
	\begin, 0.3,
	\end, 0.7,
]);
)

(
~begin_ratio = rrand(0.0, 0.5);
~end_ratio = rrand(~begin_ratio, 1.0);
~player_var_speed.set(\begin, ~begin_ratio);
~player_var_speed.set(\end, ~end_ratio);
)

~player_var_speed.set(\buf, ~buf_artobjekt6);

~player_var_speed.free;



// ~player_var_speed2 = Synth(\player_var_speed_proto, [\buf, ~buf5_rock_breakbeat, \out_bus, ~master_send]);
// ~player_var_speed2.free;


////////////////////////////////////////////////

-------------------------------------------------
изменение звуковысоты без изменения скорости
PitchShift.ar(sig, pitchRatio: stretchFactor)


-------------------------------------------------

(
~warp1 = Synth(\warp__proto, args: [
	\buf, ~buf_artobjekt1,
	\out_bus, 0,
	\pointerSpeed, 2,
	\master_send_lvl_db, -3,
]);
)

~warp1.set(\master_send_lvl_db, -12);
~warp1.set(\buf, ~buf_anna);
~warp1.set(\buf, ~buf_market);
~warp1.set(\buf, ~buf_zavtrak);
~warp1.set(\pointerSpeed, 0.25);
~warp1.free;


(
~time_stretch1 = Synth(\time_stretch__proto, args: [
	\buf, ~buf_artobjekt1,
	\master_send_lvl_db, -3,
	\out_bus, 0,
	\pointerSpeed, 0.5]
);
)

~time_stretch1.set(\master_send_lvl_db, -6);
~time_stretch1.set(\buf, ~buf_anna);
~time_stretch1.set(\buf, ~buf_market);
~time_stretch1.set(\buf, ~buf_zavtrak);
~time_stretch1.set(\pointerSpeed, 0.25);
~time_stretch1.free;



/*
~warpstretch1 = Synth(\warpstretch__proto, args: [\buf, ~buf1, \out_bus, ~master_send, \pointerSpeed, 0.25]);
~warpstretch1.free;

~warpstretch2 = Synth(\warpstretch__proto, args: [\buf, ~buf5_rock_breakbeat, \out_bus, ~master_send, \pointerSpeed, 2]);
~warpstretch2.free;
*/


//////
// пишем параллельно в буфер и потом из него играем с помощью \player_var_speed_proto
~rec_buf1 = Buffer.alloc(s, s.sampleRate * 4, 1);

(
~warpstretch_rec2 = Synth(\warpstretch__proto, args: [
	\buf, ~buf_artobjekt1,
	\out_bus, 0,
	\pointerSpeed, 2,
	\master_send_lvl_db, -96,
	\buf4rec, ~rec_buf1
]);
)
~warpstretch_rec2.free;

(
~warpstretch_rec1 = Synth(\warpstretch__proto, args: [
	\buf, ~buf_anna,
	\out_bus, 0,
	\pointerSpeed, 0.25,
	\master_send_lvl_db, -96,
	\buf4rec, ~rec_buf1
]);
)
~warpstretch_rec1.free;


(
~warpstretch_rec3 = Synth(\warpstretch__proto, args: [
	\buf, ~buf_market,
	\out_bus, 0,
	\pointerSpeed, 0.25,
	\master_send_lvl_db, -3,
	\buf4rec, ~rec_buf1
]);
)
~warpstretch_rec3.free;

(
~warpstretch_rec4 = Synth(\warpstretch__proto, args: [
	\buf, ~buf_zavtrak,
	\out_bus, 0,
	\pointerSpeed, 0.25,
	\master_send_lvl_db, -96,
	\buf4rec, ~rec_buf1
]);
)
~warpstretch_rec4.free;

~player_var_speed_recorder = Synth(\player_var_speed_proto, [\buf, ~rec_buf1, \out_bus, 0]);


(
~begin_ratio = rrand(0.0, 0.5);
~end_ratio = rrand(~begin_ratio, 1.0);
~player_var_speed_recorder.set(\begin, ~begin_ratio);
~player_var_speed_recorder.set(\end, ~end_ratio);
)

~player_var_speed_recorder.free;


//////////////////////////////////
//  fft mul


/*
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


~buf_artobjekt1 = Buffer.read(s, "D:/audio/samples/vocal/artobjekt.v2/artobjekt.v2 (We were in a gloom Arthab...) v1_voc_001.wav");


~buf_artobjekt6 = Buffer.read(s, "D:/audio/samples/vocal/artobjekt.v2/2_artobjekt.v2 (We were in a gloom Arthab...) v2_(Vocals)_006.wav");

~buf_artobjekt2_1 = Buffer.read(s, "D:/audio/samples/vocal/artobjekt.v2/2_artobjekt.v2 (We were in a gloom Arthab...) v2_(Vocals)_001.wav");

~buf_anna = Buffer.read(s, "D:/audio/samples/vocal/3anna_livia__germogen__freettscom.mp3");

~buf_market = Buffer.read(s, "D:/audio/samples/field/333650__susiq12__street_market_3.aiff");


~buf_zavtrak = Buffer.read(s, "D:/audio/samples/field/zavtrak_STE-003.wav");


SynthDef(\fft_mul_in_stream__proto, {
	arg
	  in_bus1 = 1001,
	  in_bus2 = 1002,
*/

(
~fft_mul_in_stream1 = Synth(\fft_mul_in_stream__proto, args: [
	\in_bus1, ~bin_mul_send1,
	\in_bus2, ~bin_mul_send2,
]);

~continues_player1 = Synth(\continues_player_start_pos__proto, args: [
	// \out_bus, 0,
	\out_bus, ~bin_mul_send1,
	\buf, ~buf_artobjekt1,
	// \buf, ~buf_lyra8_1,
	\loop, 1
]);

~continues_player2 = Synth(\continues_player_start_pos__proto, args: [
	// \out_bus, 0,
	\out_bus, ~bin_mul_send2,
	// \buf, ~buf_market,
	// \buf, ~buf_artobjekt2_1,
	// \buf, ~buf_lyra8_1,
	\buf, ~buf_kedy,
	\loop, 1,
	// \master_send_lvl_db, -12,
]);
)

~continues_player2.set(\buf, ~buf_market);
~continues_player1.set(\buf, ~buf_artobjekt2_1);

(
~continues_player1.free;
~continues_player2.free;
~fft_mul_in_stream1.free;
)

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


