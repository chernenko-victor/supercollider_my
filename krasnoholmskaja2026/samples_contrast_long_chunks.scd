// include samples_grains.scd

///////////////////////////////// // // ///
/// / ///  contrast
// long chunks

(
Pbindef(\player_start_pos__seq1).clear;

Pbindef(
	\player_start_pos__seq1,
	\instrument, \player_start_pos__proto,
	\buf, ~buf_artobjekt1,
	// \dur, 2,
	//\legato, 0.05, // Теперь синт будет звучать ровно 0.1 секунды (2 * 0.05)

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
	// Опционально: прыгаем по сэмплу (например, стартуем с 44100-го фрейма ~ 1-я секунда)
	// \startPos, 0
	\start_ratio, Prand((0, 0.1..1.0), inf),
).play;
)

/*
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
*/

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

Pbindef(\player_start_pos__seq1).stop;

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
