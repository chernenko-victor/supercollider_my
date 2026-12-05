// include u_distr_rnd.csd
// include ikeda.csd

(
Pbindef(\test_quadr_rnd).clear;
Pbindef(
	\test_quadr_rnd,
	\midinote, Pfunc({
		~uQuadraticMiddleCtrl.(48, 72, 0.1).floor
	}),
	\dur, StreamClutch(
		Pfunc({
			// (~uQuadraticMiddleCtrl.(1, 1000).floor) / 100
			// ((~uQuadraticMiddleCtrl.(1, 700).floor) / 100)**1.05
			~three_regions.()
		}),
		{ 0.5.coin }
	).trace,
	//\legato, 0.5,
	\legato, Pif(
		Pkey(\dur) > 0.5,
		Prand((1..12), inf) / 10,
		Prand((8..20), inf) / 10,
	),
).play;
)




=================~==================================== ==
(
Pbindef(
	\test_quadr_rnd,
	\instrument, \cheapPiano1,
).play;
)


(
Pbindef(
	\test_quadr_rnd,
	\midinote, nil,
	\degree, Pxrand(
		[
		Pfin(10, Pfunc({
				~uQuadraticMiddleCtrl.(-24, 24, 0.1).floor
		})).trace(prefix: "pfunc :: degree = "),
		Prand((0..8), {rrand(5, 25)}).trace(prefix: "prand :: degree = "),
		Pser((0..17), {rrand(5, 18)}).trace(prefix: "pser up :: degree = "),
		Pser((17..0), {rrand(5, 18)}).trace(prefix: "paser down :: degree = "),
		Ptuple([
				Prand((-3..4), {rrand(5, 11)}),
				Pseq([5, 7, 8], {rrand(5, 11)}),
				Prand((8..12), {rrand(5, 11)}),
			], {rrand(5, 11)}).trace(prefix: "ptuple :: degree = "),
		]
	, inf),
);
)

(
Pbindef(
	\test_quadr_rnd,
	\amp, Pwhite(0.1, 0.5, inf),
)
)

(
Pbindef(
	\test_quadr_rnd,
	\amp, Pwalk(
		(0.1, 0.15..0.6),
		Pwrand([-2, -1, 0, 1, 2], [0.05, 0.1, 0.15, 1, 0.1].normalizeSum, inf),
		Pseq([1, -1], inf)
	).trace(prefix: "amp = "),
)
)

(
Pbindef(
	\test_quadr_rnd,
	\att, Pkey(\legato) * 0.005,
).play;
)

(
Pbindef(
	\test_quadr_rnd,
	\scale, Scale.major,
).play;
)

(
Pbindef(
	\test_quadr_rnd,
	\scale, Scale.minor,
).play;
)

~rand_scale = Scale.choose;

(
Pbindef(
	\test_quadr_rnd,
	\scale, ~rand_scale,
).play;
)


~tuning_new = Tuning.new(#[0, 0.795, 2.251, 3.251, 4.036, 4.680, 5.915, 7.221, 8.013, 9.29, 9.930, 11.032]);

~rand_scale.tuning_(~tuning_new);


(
~narrowed_et12_tun = Tuning.new(
	(0..11).collect(_ * (1.87 ** (1/12))),
	1.87,
	"Narrowed ET12"
);
)

~rand_scale.tuning_(~narrowed_et12_tun);

/*
(
Tuning.new(
	(0..11).collect(_ * (2.08 ** (1/12))),
	2.08,
	"Stretched ET12"
);
)

(0..11).collect(_ * (2.08 ** (1/12)))

(2.08 ** (1/12))
(2 ** (1/12))

*/

============================================= === == == =

~test_clk = TempoClock.new(1);
~test_clk.beats;

(
Pbindef(\strum_seq1).clear;

	Pbindef(
	    \strum_seq1,
		\degree, Prand(
			// [1, 3, 6, 8] + Prand([0, 1, 4], 1),
			//([0, 0, 0, 0] + {rrand(1, 7)}),
			//(1 .. 20).clump(4),
			(1 .. 20).clump(4).lace(20).clump(4),
			inf
		),
		\dur, Prand((1 .. 6) * 0.25, inf),
		\strum, Pwhite(0.05, 0.5, inf),
		\legato, Pexprand(0.1, 1, inf),
		\instrument, Pser([
			Pn(\default, 10),
			Pn(\feedbackPad3, 10),
			Pn(\ikeda_sine, 50)
		], inf),
		\scale, Scale.choose,
		\amp, Pexprand(0.001, 0.3, inf),
	).play(~test_clk);
)

~test_clk.tempo = 0.3

~test_clk.tempo = 10;

(
Pbindef(
	\strum_seq1,
	\instrument, Pser([
			Pn(\default, 10),
			Pn(\feedbackPad3, 10),
			Pn(\ikeda_sine, 50)
	], inf),
);
)


(
Pbindef(
	\strum_seq1,
	\instrument, Pser([
			Pn(\player_start_pos__proto, 10),
			Pn(\feedbackPad3, 10),
			Pn(\ikeda_sine, 50)
	], inf),
	\buf, ~buf_artobjekt2_1,
    \start_ratio, Prand((0, 0.1..1.0), inf),
);
)

/*
	\instrument, \player_start_pos__proto,
	\buf, ~buf_market,
    \start_ratio, Prand((0, 0.1..1.0), inf),

    \dur, ~makeRepeatRndPattern.(
		[0.05, 0.1, 0.5, 2, 4, 6, 8, 12],
		[100,  80,  60,  3, 2, 5, 6, 7].normalizeSum
	),
	\legato, Pif(
		Pkey(\dur) > 0.5,
		Prand((1..12), inf) / 10,
		Prand((8..20), inf) / 10,
	),

(
Pbindef(
	\grain_repeat_pntr__seq,
	\buf, ~buf_artobjekt2_1,
)
)

*/



(
Pbindef(\strum_seq1).stop;
~test_clk.stop;
)

=======================================================
(
Pbindef(
	\test_quadr_rnd,
	\dur, StreamClutch(
		Pfunc({
			// (~uQuadraticMiddleCtrl.(1, 1000).floor) / 100
			// ((~uQuadraticMiddleCtrl.(1, 700).floor) / 100)**1.05
			~three_regions.()
		}),
		{ 0.5.coin }
	),
);
)


(
Pbindef(
	\test_quadr_rnd,
).stop;
)



=======================================================
(
Pbindef(
	\test_quadr_rnd,
	\instrument, \snareStein,
).play;
)

(
Pbindef(
	\test_quadr_rnd,
	\instrument, \default,
).play;
)

(
Pbindef(
	\test_quadr_rnd,
	\instrument, \ikeda_sine,
).play;
)


(
Pbindef(
	\test_quadr_rnd,
	\freq, Pseq([4000, 6000, 8000], inf));
)

(
Pbindef(
	\test_quadr_rnd,
	\freq, Pwalk([(12..1), (9..-3)] * 1000, stepPattern: Pser([1, 2], inf), directionPattern: 1),
	\amp, Pwhite(0.03, 0.07, inf),
);
)

(
Pbindef(
	\test_quadr_rnd,
	\freq, Pwalk([(12..1), (9..-3)] * 1000, stepPattern: Pser([1, 2], inf), directionPattern: 1),
	\amp, Pwhite(0.03, 0.07, inf),
)
* Pwalk((2..13), stepPattern: Pser([1, 2], inf), directionPattern: 1);
)

(
Pbindef(
	\test_quadr_rnd,
	\freq, Pwalk([(12..1), (9..-3)] * 1000, stepPattern: Pser([1, 2], inf), directionPattern: 1),
	\amp, Pwhite(0.03, 0.07, inf),
)
* Prand([Pn(0.7, 16), Pn(0.5, 23), Pn(0.32, 16), Pn(0.01, 7)], inf)
// * Pwalk((2..13), stepPattern: Pser([1, 2], inf), directionPattern: 1);
)

(
Pbindef(
	\test_quadr_rnd,
	\freq, Pwalk([(5..12), (9..-7)] * 500, stepPattern: Pser([1, 2, 4, -1, -2, -4], inf), directionPattern: 1),
	\amp, Pwhite(0.03, 0.07, inf),
)
* Prand([Pn(0.7, 16), Pn(0.5, 23), Pn(0.32, 16), Pn(0.01, 7)], inf)
* Pwalk((2..13), stepPattern: Pser([1, 2], inf), directionPattern: 1);
)


(
Pbindef(
	\test_quadr_rnd,
	\freq, nil,
	\degree, nil,
	\midinote, Pfunc({
		~uQuadraticMiddleCtrl.(48, 72, 0.1).floor
	}),
).play;
)


Pbindef(\test_quadr_rnd).stop;


