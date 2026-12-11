// turn on loopMIDI
// include contrast.csd
// include repeat.csd


MIDIClient.init;

// MIDIIn.connectAll;

m = MIDIOut(1);


// m.noteOn(0, 40, 60);
// m.noteOff(0, 40, 60);
m.allNotesOff(16);

~cb__clk = TempoClock.new(150 / 60);

(
Pbindef(\cb_midi,
    \type, \midi,         // Говорим паттерну отправлять MIDI, а не генерировать аудио
    \midiout, m,          // Передаем наш MIDI-выход
    \chan, 0,             // MIDI-канал (0 = 1-й канал)
    \midinote, Pseq([60, 62, 64, 67] - 20, inf), // Ноты в формате MIDI (60 = До первой октавы)
    \dur, 0.25,
    \amp, 0.6             // Громкость, которая автоматически пересчитается в Velocity (0-127)
).play(~cb__clk);
)


(
Pbindef(
	\cb_midi,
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
);
)

(
Pbindef(
	\cb_midi,
	\dur, 0.25,
)
)

// melody
(
Pbindef(
	\cb_midi,
	\midinote, Prand((0..8) + 30, inf),
);
)

(
Pbindef(
	\cb_midi,
	\midinote, Pxrand(
		[
		Prand((0..8) + 30, {rrand(5, 25)}),
		Pser((0..17) + 24, {rrand(5, 18)}),
		Pser((17..0) + 31, {rrand(5, 18)}),
		Ptuple([
				Prand((-3..4), {rrand(5, 11)}),
				Pseq([5, 7, 8], {rrand(5, 11)}),
				Prand((8..12), {rrand(5, 11)}),
			], {rrand(5, 11)}) + 27,
		]
	, inf).trace,
);
)

(
Pbindef(
	\cb_midi,
	\dur, ~makeRepeatRndPattern.(
		[0.05, 0.1, 0.5, 2, 4, 6, 8, 12],
		[100,  80,  60,  3, 2, 5, 6, 7].normalizeSum
	),
);
)

(
Pbindef(
	\cb_midi,
	\dur, StreamClutch(
		Pfunc({
			~three_regions.()
		}),
		{ 0.5.coin }
	),
);
)

(
Pbindef(
	\cb_midi,
	\amp, Pwhite(0.7, 0.9, inf),
);
)

(
Pbindef(
	\cb_midi,
	\dur, Prand(((1..6) ++ [Rest(2), Rest(4)]) * 0.25, inf),
);
)

(
Pbindef(
	\cb_midi,
	\dur, StreamClutch(
		Pfunc({
			// (~uQuadraticMiddleCtrl.(1, 1000).floor) / 100
			// ((~uQuadraticMiddleCtrl.(1, 700).floor) / 100)**1.05
			~three_regions.()
		}),
		{ 0.5.coin }
	),
	\midinote, Pseq([60, 62, 64, 67] - 20, inf),
);
)

Pbindef(\cb_midi).pause;
Pbindef(\cb_midi).resume;

Pbindef(\cb_midi).stop;



// ================================
//         CC
//
// ======================== =======



(
Pbindef(\tr_ba_cc,
    \type, \midi,
    \midiout, m,          // Ваш текущий MIDI-выход m
    \chan, 0,             // Тот же MIDI-канал

    \midicmd, \control,   // Главное изменение: переключаемся в режим CC!
    \ctlNum, 1,           // Номер контроллера (например, 1 — колесо модуляции, 74 — яркость/cutoff)

    // Значение CC (должно быть целым числом в диапазоне от 0 до 127)
    // Используем Pseg, чтобы плавно крутить ручку вверх и вниз
	\control, Pser((32, 36..120), inf).asInteger.trace,          // Обязательно округляем до целых чисел

    \dur, 1            // Как часто отправлять значения (чем меньше шаг, тем плавнее движение)
).play;         // Запускаем по той же сетке, что и ноты
)

Pbindef(\tr_ba_cc).stop;
