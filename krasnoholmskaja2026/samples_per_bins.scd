// include sample_grain.scd

(
SynthDef(\fft_arbitrary_in_stream__proto, {
	arg
	  in_bus1 = 1001,
	  in_bus2 = 1002,
	  buf4rec = 1000,
	  out_bus = 0,
	  master_send_lvl_db = 0.0;

    var out, in1, chain1, in2, chain2;

	in1 = In.ar(in_bus1, 2);
	in2 = In.ar(in_bus2, 2);

	chain1 = FFT(LocalBuf(2048, 1), in1);
	chain2 = FFT(LocalBuf(2048, 1), in2);

	// Применяем pvcalc к каждому каналу отдельно через .collect
	// И передаем 2048 (размер LocalBuf)
	chain1 = chain1.collect({ |ch|
		ch.pvcalc(2048, { |mags, phases|
			[
				mags * {1.5.rand}.dup(mags.size),
				phases + {pi.rand}.dup(phases.size)
			];
			/*
			// adapte this to one channel first

//////// Try uncommenting each of these lines in turn and re-running the synth:
        [mags * {1.5.rand}.dup(mags.size), phases + {pi.rand}.dup(phases.size)]; // Arbitrary filter, arbitrary phase shift
        //[mags.reverse, phases.reverse]; // Upside-down!
        //[mags.differentiate, phases.differentiate]; // Differentiate along frequency axis
        //[mags[30..] ++ mags[..30], phases[30..] ++ phases[..30]]; // ".rotate" doesn't work directly, but this is equivalent

          */

		}, frombin: 0, tobin: 250, zeroothers: 0);
	});

	out = IFFT(chain1);

	Out.ar(
		out_bus,
		dbamp(master_send_lvl_db) * out
	);
}).add;


~fft_arbitrary_send1 = Bus.audio(s, 2);
)

(
~fft_arbitrary1 = Synth(\fx_fft_scramble_proto, args: [
	\in_bus, ~fft_arbitrary_send1]);

~continues_player_fft_arbitrary1 = Synth(\continues_player_start_pos__proto, args: [
	// \out_bus, 0,
	\out_bus, ~fft_arbitrary_send1,
	\buf, ~buf_artobjekt1,
	\loop, 1
]);
)

(
~continues_player_fft_arbitrary.free;
~fft_arbitrary1.free;
)