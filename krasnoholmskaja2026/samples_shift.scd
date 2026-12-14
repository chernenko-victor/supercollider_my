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
	\buf, ~buf_artobjekt2_1,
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
	\out_bus, 2,
).play;
)

(
Pbindef(
	\fft_mag_shift_in_stream__seq1,
	\buf, ~buf_anna,
)
)

~fft_mag_shift_in_stream1.set(\stretch, 0.3);
~fft_mag_shift_in_stream1.set(\shift, -20);


~fft_mag_shift__stretch_ctrl = Bus.control(s, 1);
~fft_mag_shift__stretch_ctrl.set(1.3);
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
	\out_bus, 0,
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


// // /  - - /- /- / -/ /-- /- -- - - - -- - - -    -
(
~time_stretch1 = Synth(\time_stretch__proto, args: [
	\buf, ~buf_artobjekt1,
	\master_send_lvl_db, -3,
	\out_bus, 0,
	\pointerSpeed, 0.25]
);
)

~time_stretch1.set(\master_send_lvl_db, -6);
~time_stretch1.set(\buf, ~buf_anna);
~time_stretch1.set(\buf, ~buf_market);
~time_stretch1.set(\buf, ~buf_zavtrak);
~time_stretch1.set(\pointerSpeed, 0.15);
~time_stretch1.set(\out_bus, 2);


~time_stretch1.free;


~time_stretch1.set(\out_bus, 2);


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
	\out_bus, 2,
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

// stretch = MouseX.kr(-10.1, 10.1);

	// shift = SinOsc.kr(0.5).range(5, 100);
	// shift = LFNoise2.kr(0.5).range(5, 100);
	// shift = MouseY.kr(0, 10).floor;
~fft_bin_shift_in_stream1.set(\stretch, 0.3);
~fft_bin_shift_in_stream1.set(\shift, -80);


~fft_bin_shift__stretch_ctrl = Bus.control(s, 1);
~fft_bin_shift__stretch_ctrl.set(0.3);
~fft_bin_shift_in_stream1.set(\stretch, ~fft_bin_shift__stretch_ctrl.asMap);


~fft_bin_shift__shift_ctrl = Bus.control(s, 1);
~fft_bin_shift__shift_ctrl.set(-10);
~fft_bin_shift_in_stream1.set(\shift, ~fft_bin_shift__shift_ctrl.asMap);


~fft_bin_shift__stretch_lfo = { LFNoise2.kr(0.1).exprange(0.1, 5) }.play(outbus: ~fft_mag_shift__stretch_ctrl);
~fft_bin_shift__stretch_lfo.free;


// = =    = = =  =     == =     =  = =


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

