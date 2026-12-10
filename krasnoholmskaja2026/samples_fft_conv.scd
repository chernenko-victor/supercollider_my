
(
~fft_mul_in_stream1 = Synth(\fft_mul_in_stream__proto, args: [
	\in_bus1, ~bin_mul_send1,
	\in_bus2, ~bin_mul_send2,
]);

~continues_player1 = Synth(\continues_player_start_pos__proto, args: [
	// \out_bus, 0,
	\out_bus, ~bin_mul_send1,
	// \buf, ~buf_bell_tree,
	\buf, ~buf_lyra8_1,
	\loop, 1
]);

~continues_player2 = Synth(\continues_player_start_pos__proto, args: [
	// \out_bus, 0,
	\out_bus, ~bin_mul_send2,
	// \buf, ~buf_market,
	// \buf, ~buf_artobjekt2_1,
	// \buf, ~buf_lyra8_1,
	// \buf, ~buf_kedy,
	\buf, ~buf_bell_tree,
	\loop, 1,
	// \master_send_lvl_db, -12,
]);
)


~continues_player2.set(\buf, ~buf_guiro_long);
~continues_player2.set(\buf, ~buf_bell_tree);

~continues_player1.set(\buf, ~buf_market);
~continues_player1.set(\buf, ~buf_artobjekt2_1);
~continues_player1.set(\buf, ~buf_kedy);

(
~continues_player1.free;
~continues_player2.free;
~fft_mul_in_stream1.free;
)


// change ~continues_player1 to someone else e.g. shift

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
