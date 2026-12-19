// ~gran_contrast1 = Synth(\gran_contrast__proto, args: [\buf, ~buf_zavtrak]);

~gran_contrast1 = Synth(\gran_contrast__proto, args: [\buf, ~buf_artobjekt6_mono]);



~gran_contrast1.set(\buf, ~buf_anna_mono);

~gran_contrast1.set(\master_send_lvl_db, -12);



~gran_contrast1.free;

// ~buf_artobjekt1.play;


/////////////////////////////////////////////
(
~gran_contrast_transp1 = Synth(\gran_contrast_transp__proto, args: [
	\buf, ~buf_artobjekt6_mono,
	\master_send_lvl_db, -24;
]);
)

~gran_contrast_transp1.set(\buf, ~buf_artobjekt1_mono);

~gran_contrast_transp1.set(\buf, ~buf_snow_walk_mono);



~gran_contrast_transp1.set(\grain_dur_ratio, 0.05);
~gran_contrast_transp1.set(\grain_dur_ratio, 0.1);


~gran_contrast_transp1.set(\buf, ~buf_anna_mono);

~gran_contrast_transp1.set(\buf, ~buf_snow_walk_mono);

~gran_contrast_transp1.set(\master_send_lvl_db, -12);

////////////////////
~gran_contrast_transp_rate = Bus.control(s, 1);
~gran_contrast_transp_rate.set(0.5); // начальное значение

// Передача из другого синта
(
~grain_rate_lfo = {
	// SinOsc.kr(0.5).exprange(0.5, 2.0);
	LFNoise0.kr(0.3).range(0.5, 1.0);
}.play(outbus: ~gran_contrast_transp_rate);
)
~gran_contrast_transp1.set(\grain_rate, ~gran_contrast_transp_rate.asMap);


/////////////////
~gran_contrast_transp1.set(\center_pos_ratio, 0.01);

~gran_contrast_transp_center_pos = Bus.control(s, 1);
~gran_contrast_transp_center_pos.set(0.99); // начальное значение

// Передача из другого синта
~center_pos_lfo = { LFNoise2.kr(0.5).range(0.01, 0.99) }.play(outbus: ~gran_contrast_transp_center_pos);

~gran_contrast_transp1.set(\center_pos_ratio, ~gran_contrast_transp_center_pos.asMap);


////////////////
(
~gran_contrast_transp1.free;
~grain_rate_lfo.free;
~center_pos_lfo.free;
)