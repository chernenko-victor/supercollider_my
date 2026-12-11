/////////////////////
(
~fx_fft_scramble1 = Synth(\fx_fft_scramble_proto, args: [
	\in_bus, ~fft_scrambler_send1]);

~continues_player1 = Synth(\continues_player_start_pos__proto, args: [
	// \out_bus, 0,
	\out_bus, ~fft_scrambler_send1,
	\buf, ~buf_artobjekt1,
	\loop, 1
]);
)

(
~continues_player1.free;
~fx_fft_scramble1.free;
)


//////////////////////

(
~fx_fft_conformal1 = Synth(\fx_fft_conformal_proto, args: [
	\in_bus, ~fft_conformal_send1]);

~continues_player1 = Synth(\continues_player_start_pos__proto, args: [
	// \out_bus, 0,
	\out_bus, ~fft_conformal_send1,
	\buf, ~buf_artobjekt1,
	\loop, 1
]);
)

(
~continues_player1.free;
~fx_fft_conformal1.free;
)



////////////////////////////

(
~fft_mag_freeze_in_stream1 = Synth(\fft_mag_freeze_in_stream__proto, args: [
	\in_bus1, ~fft_mag_freeze_send1
]);

~continues_player1 = Synth(\continues_player_start_pos__proto, args: [
	// \out_bus, 0,
	\out_bus, ~fft_mag_freeze_send1,
	// \buf, ~buf_bell_tree,
	\buf, ~buf_artobjekt1,
	\loop, 1
]);
)

(
~continues_player1.free;
~fft_mag_freeze_in_stream1.free;
)


////////////////////// =========================
//  2 operators
//
//////////////////////
==================================

/*
simply use radio!!!


~fft_conformal_send2 = Bus.audio(s, 2);
~player_start_pos_send2 = Bus.audio(s, 2);


(
~fx_fft_conformal1 = Synth(\fx_fft_conformal_proto, args: [
	\in_bus, ~fft_conformal_send2
]);


~fft_mag_shift_in_stream2 = Synth(\fft_mag_shift_in_stream__proto, args: [
	\in_bus, ~player_start_pos_send2,
	\out_bus, ~fft_conformal_send2
]);


Pbindef(\grain_repeat_pntr__seq4).clear;

Pbindef(
	\grain_repeat_pntr__seq4,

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
	\out_bus, ~player_start_pos_send2,
).play;
)

~fft_mag_shift_in_stream2.set(\stretch, 1.3);
~fft_mag_shift_in_stream2.set(\shift, 1);


~fft_mag_shift__stretch_ctr2 = Bus.control(s, 1);
~fft_mag_shift__stretch_ctr2.set(1.3);
~fft_mag_shift_in_stream2.set(\stretch, ~fft_mag_shift__stretch_ctr2.asMap);


~fft_mag_shift__shift_ctr2 = Bus.control(s, 1);
~fft_mag_shift__shift_ctr2.set(-10);
~fft_mag_shift_in_stream2.set(\shift, ~fft_mag_shift__shift_ctr2.asMap);


~fft_mag_shift__stretch_lfo = { LFNoise2.kr(0.1).exprange(0.1, 5) }.play(outbus: ~fft_mag_shift__stretch_ctr2);
~fft_mag_shift__stretch_lfo.free;

(
Pbindef(\grain_repeat_pntr__seq4).stop;
~fft_mag_shift_in_stream2.free;
~fx_fft_conformal1.free;
)
*/