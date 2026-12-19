// include sample_grain.scd

(
SynthDef(\fft_randbins_in_stream__proto, {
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


	chain1 = PV_RandComb(chain1, MouseY.kr > 0.5, Impulse.kr(0.4));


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

/////////////////////
(
~fft_randbins_in_stream1 = Synth(\fft_randbins_in_stream__proto, args: [
	\in_bus1, ~fft_randbins_in_send1]);

~continues_player_randbin1 = Synth(\continues_player_start_pos__proto, args: [
	// \out_bus, 0,
	\out_bus, ~fft_randbins_in_send1,
	\buf, ~buf_artobjekt1,
	\loop, 1
]);
)

(
~continues_player_randbin1.free;
~fft_randbins_in_stream1.free;
)