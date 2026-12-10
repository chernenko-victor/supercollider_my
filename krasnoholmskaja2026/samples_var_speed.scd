(
~player_var_speed = Synth(\player_var_speed_proto, [
	\buf, ~buf_artobjekt1,
	\out_bus, 0, // ~master_send
	\begin, 0.3,
	\end, 0.7,
]);
)

(
~player_var_speed1_change_start = {
  ~begin_ratio = rrand(0.0, 0.5);
  ~end_ratio = rrand(~begin_ratio, 1.0);
  ~player_var_speed.set(\begin, ~begin_ratio);
  ~player_var_speed.set(\end, ~end_ratio);
}
)


~player_var_speed1_change_start.();

(
Pbindef(\player_var_speed__seq).clear;

Pbindef(
	\player_var_speed__seq,
    \dur, ~makeRepeatRndPattern.(
		[0.05, 0.1, 0.5, 2, 4, 6, 8, 12],
		[100,  80,  60,  3, 2, 5, 6, 7].normalizeSum
	),
	\legato, Pif(
		Pkey(\dur) > 0.5,
		Prand((1..12), inf) / 10,
		Prand((8..20), inf) / 10,
	),
	\set_start_ratio, Pfunc({
		~player_var_speed1_change_start.();
	}),
	\amp, 0,
).play;
)



~player_var_speed.set(\buf, ~buf_artobjekt6);

(
Pbindef(\player_var_speed__seq).stop;
~player_var_speed.free;
)

// ~player_var_speed2 = Synth(\player_var_speed_proto, [\buf, ~buf5_rock_breakbeat, \out_bus, ~master_send]);
// ~player_var_speed2.free;
================================================================


//////
// пишем параллельно в буфер и потом из него играем с помощью \player_var_speed_proto
~rec_buf1 = Buffer.alloc(s, s.sampleRate * 4, 1);

(
~warpstretch_rec2 = Synth(\warpstretch__proto, args: [
	\buf, ~buf_artobjekt1,
	\out_bus, 0,
	\pointerSpeed, 2,
	\master_send_lvl_db, -96,
	\buf4rec, ~rec_buf1
]);
)
~warpstretch_rec2.free;

(
~warpstretch_rec1 = Synth(\warpstretch__proto, args: [
	\buf, ~buf_anna,
	\out_bus, 0,
	\pointerSpeed, 0.25,
	\master_send_lvl_db, -96,
	\buf4rec, ~rec_buf1
]);
)
~warpstretch_rec1.free;


(
~warpstretch_rec3 = Synth(\warpstretch__proto, args: [
	\buf, ~buf_market,
	\out_bus, 0,
	\pointerSpeed, 0.25,
	\master_send_lvl_db, -96,
	\buf4rec, ~rec_buf1
]);
)
~warpstretch_rec3.free;

(
~warpstretch_rec4 = Synth(\warpstretch__proto, args: [
	\buf, ~buf_zavtrak,
	\out_bus, 0,
	\pointerSpeed, 0.25,
	\master_send_lvl_db, -96,
	\buf4rec, ~rec_buf1
]);
)
~warpstretch_rec4.free;

~player_var_speed_recorder = Synth(\player_var_speed_proto, [\buf, ~rec_buf1, \out_bus, 0]);


(
~player_var_speed_recorder_set_start = {
	~begin_ratio = rrand(0.0, 0.5);
	~end_ratio = rrand(~begin_ratio, 1.0);
	~player_var_speed_recorder.set(\begin, ~begin_ratio);
	~player_var_speed_recorder.set(\end, ~end_ratio);
};
)

~player_var_speed_recorder_set_start.();


(
Pbindef(\player_var_speed_recorder__seq).clear;

Pbindef(
	\player_var_speed_recorder__seq,
    \dur, ~makeRepeatRndPattern.(
		[0.05, 0.1, 0.5, 2, 4, 6, 8, 12],
		[100,  80,  60,  3, 2, 5, 6, 7].normalizeSum
	),
	\legato, Pif(
		Pkey(\dur) > 0.5,
		Prand((1..12), inf) / 10,
		Prand((8..20), inf) / 10,
	),
	\set_start_ratio, Pfunc({
		~player_var_speed_recorder_set_start.();
	}),
	\amp, 0,
).play;
)

(
Pbindef(\player_var_speed_recorder__seq).stop;
~player_var_speed_recorder.free;
)