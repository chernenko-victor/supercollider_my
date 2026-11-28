===============================================

семплы (sampling)

===============================================

(
// Загружаем семпл в специальную область памяти - буфер (Buffer). Это одномерный массив чисел, индексы начинаются с 0/
~buf1 = Buffer.read(s, "D:/audio/samples/pf/04-mic2-231205_1439.wav"); // Путь к файлу надо заменить
~buf1.numChannels; //показывает кол-во каналов
// ~buf1.play;

~buf2_chnl1 = Buffer.readChannel(s, "D:/audio/music/chernenko/lyra8_230426_2.wav", channels: [0]);
~buf2_chnl1.numChannels;
// ~buf2_chnl1.play;

~buf3_chnl1 = Buffer.readChannel(s, "D:/audio/samples/vocal/numbers.wav", channels: [0]);
~buf3_chnl1.numChannels;
// ~buf3_chnl1.play;


~buf4_glitch_loops = Buffer.read(s, "C:/home/Admin/audio/44446__looplicator__glitch-loops-102025/830048__looplicator__128-bpm-industrial-glitch-loop-15441-wav.wav");
~buf4_glitch_loops.numChannels;

~buf5_rock_breakbeat = Buffer.read(s, "D:/audio/samples/perc/570888__kaypira_fp__drum-loop-120bpm-rock-breakbeat.wav");
)


~buf1.play;
~buf5_rock_breakbeat.play;


///////////////////////////////////////////
//         Подготовка к работе
///////////////////////////////////////////

// Надо запустить код из lib/fx.scd
// lib/sample.scd

// Включаем финальную обработку
(
~master = Synth(\master_proto, [\in_bus, ~master_send]);
)


////////////////////////////////////
(
SynthDef(\player__proto, {
	arg buf = 0, out_bus = 0, master_send_lvl_db = 0.0, rate = 1.0, loop = 0;
	var out;
	out = PlayBuf.ar(
		2,
		bufnum: buf,
		rate: rate * BufRateScale.kr(buf),
		/*
		trigger: 1.0,
		startPos: 0.0,
		*/
		loop: loop,
		doneAction: 2
	);
	Out.ar(
		out_bus,
		dbamp(master_send_lvl_db) * out
	);
}).add;
)


~player1 = Synth(\player__proto, [\buf, ~buf1, \out_bus, ~master_send, \rate, 0.5]);
~player1.set(\rate, -1);
~player1.free;


~player2 = Synth(\player__proto, [\buf, ~buf5_rock_breakbeat, \out_bus, ~master_send, \rate, -1, \loop, 1]);
~player2.set(\rate, -0.3);
~player2.free;



/*
(
SynthDef(\player_start_pos__proto, {
	arg buf = 0, out_bus = 0, master_send_lvl_db = 0.0, rate = 1.0, loop = 0;
	var out;
	out = PlayBuf.ar(
		2,
		bufnum: buf,
		rate: rate * BufRateScale.kr(buf),
		// trigger: 1.0,
		startPos: 0.0,
		// startPos: start_ratio * BufFrames.kr(bufnum),
		loop: loop,
		doneAction: 2
	);
	Out.ar(
		out_bus,
		dbamp(master_send_lvl_db) * out
	);
}).add;
)
*/

(
SynthDef(\player_start_pos__proto, {
	// Добавили gate для управления из Pbind, и startPos
	arg buf = 0, out_bus = 0, master_send_lvl_db = 0.0, rate = 1.0, loop = 0, gate = 1, startPos = 0, start_ratio = 0;
	var out, env;

	// Огибающая Attack-Sustain-Release.
	// При gate=0 она плавно закроется за 0.01 сек (без щелчка) и уничтожит синт (doneAction: 2)
	env = EnvGen.ar(Env.asr(0.005, 1, 0.01), gate, doneAction: 2);

	out = PlayBuf.ar(
		2,
		bufnum: buf,
		rate: rate * BufRateScale.kr(buf),
		// startPos: startPos, // Теперь позиция кастомизируется
		startPos: start_ratio * BufFrames.kr(buf)
		loop: loop
	);

	Out.ar(
		out_bus,
		dbamp(master_send_lvl_db) * out * env // Умножаем звук на огибающую
	);
}).add;
)



/*
(
~player_start_pos = Synth(\player_start_pos__proto, [
	\buf, ~buf5_rock_breakbeat,
	// \out_bus, ~master_send,
	\rate, -1,
	\loop, 1
]);
)
~player_start_pos.set(\rate, -0.3);
~player_start_pos.free;


(
Pbindef(
	\player_start_pos__seq1,
).clear;

)

(
Pbindef(
	\player_start_pos__seq1,
	\instrument, \player_start_pos__proto,
	\buf, ~buf5_rock_breakbeat,
	// \rate, -1,
	// \loop, 1,
	\dur, 2,
	\legato, 0.05,
).play;
)

(
Pbindef(
	\player_start_pos__seq1,
	\dur, 5,
	\buf, ~buf1,
);
)
*/


(
Pbindef(\player_start_pos__seq1).clear;
)

(
Pbindef(
	\player_start_pos__seq1,
	\instrument, \player_start_pos__proto,
	\buf, ~buf5_rock_breakbeat,
	\dur, 2,
	\legato, 0.05, // Теперь синт будет звучать ровно 0.1 секунды (2 * 0.05)

	// Опционально: прыгаем по сэмплу (например, стартуем с 44100-го фрейма ~ 1-я секунда)
	// \startPos, 0
	\start_ratio, Prand((0, 0.1..1.0), inf),
).play;
)


(
Pbindef(
	\player_start_pos__seq1,
	\buf, ~buf3_chnl1,
	\legato, 2,
)
)


~buf_artobjekt1 = Buffer.read(s, "D:/audio/samples/vocal/artobjekt.v2/artobjekt.v2 (We were in a gloom Arthab...) v1_voc_001.wav");


(
Pbindef(
	\player_start_pos__seq1,
	\buf, ~buf_artobjekt1,
	\legato, 0.1,
)
)


// все равное мало гранулятора
// а длинные очень часто
// как еще  раздвинуть  и выдавать длинные серии ????
(
Pbindef(
	\player_start_pos__seq1,
	\dur, StreamClutch(
		Pfunc({
			// (~uQuadraticMiddleCtrl.(1, 1000).floor) / 100
			// ((~uQuadraticMiddleCtrl.(1, 700).floor) / 100)**1.05
			~three_regions.()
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

Pbindef(\player_start_pos__seq1).stop;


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


// BufRd - свободное управление скоростью и направлением воспроизведения
(
SynthDef(\player_var_speed_proto, {
	arg buf = 0, out_bus = 0, master_send_lvl_db = 0.0, begin = 0, end = 1;
	var out, trig_rnd, len;
	trig_rnd = Dust.kr(1);
	len = TRand.kr(0.1, 1.0, trig_rnd).poll;
	out = BufRd.ar(
		2,
		buf,
		LFNoise1.ar(1) * BufFrames.ir(buf) * len
		// Варианты обхода буфера:
		// SinOsc.ar(0.1, 0, 0.5, 0.5) * BufFrames.ir(buf) // последовательное изменение направления
/*
		(1-LFSaw.ar(BufDur.ir(buf).reciprocal)).
		    range(BufFrames.ir(buf) * begin, BufFrames.ir(buf) * end)
		// Обратное воспроизведение части семпла
*/
	);
	Out.ar(
		out_bus,
		dbamp(master_send_lvl_db) * out
	);
}).add;
)

~buf1.play;

~player_var_speed = Synth(\player_var_speed_proto, [\buf, ~buf1, \out_bus, ~master_send]);
~player_var_speed.free;
// , \begin, 0.3, \end, 0.7


~player_var_speed2 = Synth(\player_var_speed_proto, [\buf, ~buf5_rock_breakbeat, \out_bus, ~master_send]);
~player_var_speed2.free;
////////////////////////////////////////////////


// ~granulator1 = Synth(\granulator_rate_ctrl_rec_1fx_send__proto, [\buf, ~buf2_chnl1, \out_bus, ~master_send]);

(
{
	arg buf = 1000;
	var trig, rate;
	var raw = LFNoise2.kr(0.2).clip2(1);
    var dur = Select.kr(raw > 0, [
        raw.lincurve(-1, 0, 0.005, 0.05, 8),
        raw.lincurve(0, 1, 3, 4, -8)
    ]); // Контрастные длительности - или очень короткие, или длинные
	rate = 1/dur;
	// rate = ((LFNoise2.kr(0.3).exprange(0.01, 50))**(-1));

	trig = Impulse.kr(
		rate.poll
	);

	TGrains.ar(
		numChannels: 2,
		trigger: trig,
		bufnum: buf,
		centerPos: BufDur.kr(buf) * LFNoise2.kr(1).range(0.01, 0.99),
		dur: BufDur.kr(buf) * 0.1,
		amp: 1,
	);
}.play(args: [\buf, ~buf3_chnl1]);
)

-------------------------------------------------
изменение звуковысоты без изменения скорости
PitchShift.ar(sig, pitchRatio: stretchFactor)


-------------------------------------------------
изменение скорости без изменения звуковысоты (time stretch)

(
SynthDef(\warp__proto, {
	arg buf = 0, out_bus = 0, master_send_lvl_db = 0.0, pointerSpeed = 0.5;
	var out;
    var pointer = LFSaw.ar(pointerSpeed / BufDur.ir(~buf1)).range(0, 1);
    out = Warp1.ar(1, ~buf1, pointer, freqScale: 1, windowSize: 0.1, overlaps: 8);
	Out.ar(
		out_bus,
		dbamp(master_send_lvl_db) * out
	);
}).add;
)

~warp1 = Synth(\warp__proto, args: [\buf, ~buf1, \out_bus, ~master_send, \pointerSpeed, 2]);
~warp1.free;


//////
Другой вариант
(
SynthDef(\time_stretch__proto, {
	arg buf = 0, out_bus = 0, master_send_lvl_db = 0.0, pointerSpeed = 0.5;
	var out;
	var stretchFactor = 1/pointerSpeed; // 2 = медленнее в 2 раза
    var sig = PlayBuf.ar(1, buf, BufRateScale.kr(buf) / stretchFactor, loop: 1);
    out = PitchShift.ar(sig, pitchRatio: stretchFactor); // Возвращаем высоту
	Out.ar(
		out_bus,
		dbamp(master_send_lvl_db) * out
	);
}).add;
)

~time_stretch1 = Synth(\time_stretch__proto, args: [\buf, ~buf1, \out_bus, ~master_send, \pointerSpeed, 0.5]);
~time_stretch1.free;


//////
// WarpOverlap (из sc3-plugins, библиотека JoshUGens)
// дополнительно запись во временный буфер
(
// stretch = 30 означает очень сильное замедление
SynthDef(\warpstretch__proto, {
	arg buf = 0, out_bus = 0, master_send_lvl_db = 0.0, pointerSpeed = 0.5, buf4rec = 1000, buf4rec_lvl_db = 0.0;
	var out;
	var stretchFactor = 1/pointerSpeed; // 2 = медленнее в 2 раза
    out = WarpOverlap.ar(1, buf, overlaps: 8, stretch: stretchFactor, windowsize: 6) * 0.3;
	Out.ar(
		out_bus,
		dbamp(master_send_lvl_db) * out
	);
	RecordBuf.ar(out, buf4rec, loop: 1, doneAction: 0);
}).add;
)

~warpstretch1 = Synth(\warpstretch__proto, args: [\buf, ~buf1, \out_bus, ~master_send, \pointerSpeed, 0.25]);
~warpstretch1.free;

~warpstretch2 = Synth(\warpstretch__proto, args: [\buf, ~buf5_rock_breakbeat, \out_bus, ~master_send, \pointerSpeed, 2]);
~warpstretch2.free;


//////
// пишем параллельно в буфер и потом из него играем с помощью \player_var_speed_proto
~rec_buf1 = Buffer.alloc(s, s.sampleRate * 4, 1);

(
~warpstretch_rec2 = Synth(\warpstretch__proto, args: [
	\buf, ~buf5_rock_breakbeat,
	\out_bus, ~master_send,
	\pointerSpeed, 2,
	\master_send_lvl_db, -96,
	\buf4rec, ~rec_buf1
]);
)
~warpstretch_rec2.free;

(
~warpstretch_rec1 = Synth(\warpstretch__proto, args: [
	\buf, ~buf1,
	\out_bus, ~master_send,
	\pointerSpeed, 0.25,
	\master_send_lvl_db, -96,
	\buf4rec, ~rec_buf1
]);
)
~warpstretch_rec1.free;


(
~warpstretch_rec3 = Synth(\warpstretch__proto, args: [
	\buf, ~buf2_chnl1,
	\out_bus, ~master_send,
	\pointerSpeed, 0.25,
	\master_send_lvl_db, -3,
	\buf4rec, ~rec_buf1
]);
)
~warpstretch_rec3.free;

(
~warpstretch_rec4 = Synth(\warpstretch__proto, args: [
	\buf, ~buf4_glitch_loops,
	\out_bus, ~master_send,
	\pointerSpeed, 0.25,
	\master_send_lvl_db, -96,
	\buf4rec, ~rec_buf1
]);
)
~warpstretch_rec4.free;

~player_var_speed_recorder = Synth(\player_var_speed_proto, [\buf, ~rec_buf1, \out_bus, ~master_send]);
~player_var_speed_recorder.free;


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


