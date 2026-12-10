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

//////////////////////