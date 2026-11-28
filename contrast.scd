// include u_distr_rnd.csd
// include ikeda.csd

SCLOrkSynths.gui;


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


(
Pbindef(
	\test_quadr_rnd,
).stop;
)

(
Pbindef(
	\test_quadr_rnd,
	\instrument, \cheapPiano1,
).play;
)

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
	\midinote, Pfunc({
		~uQuadraticMiddleCtrl.(48, 72, 0.1).floor
	}),
).play;
)


Pbindef(\test_quadr_rnd).stop;


