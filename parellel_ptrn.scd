(
Pbindef(\core1).clear;

Pbindef(\core1,
    \instrument, \bubble,
    \out,        ~bus.index,
    \freq,       Pgeom(170, (1500/170) ** (1/159), 24),
	// \dur,        Pgeom(1.4, (0.07/1.4) ** (1/159), 24),
	\dur,        0.25,
    \legato,     3,
    \amp,        0.2,
    \pan,        Prand([-0.12, -0.04, 0.04, 0.12], inf)
);

Pbindef(\core2).clear;
Pbindef(\core2,
    \instrument, \bubble,
    \out,        ~bus.index,
    \freq,       Pgeom(1000, (1500/170) ** (1/159), 24),
	// \dur,        Pgeom(1.4, (0.07/1.4) ** (1/159), 24),
	\dur,        0.25,
    \legato,     3,
    \amp,        0.2,
    \pan,        Prand([-0.12, -0.04, 0.04, 0.12], inf)
);
)

~clk_form = TempoClock(1);
~clk_form.stop;

// (
// ~test_func = {
// 	rrand(0, 10).postln;
// }
// )
//
// ~test_func.();
// ~test_func.();

~clk1 = TempoClock(1);


Pbindef(\core1).stop;
Pbindef(\core2).stop;

(
~clk1.tempo = 1;

~clk_form.sched(0, {
	// ~clk1.tempo = 1;
	~clk1.tempo = ~clk1.tempo / 1.1;
	["tempo changed ", ~clk1.tempo].postln;
	5;
});

Pseq([
		Pbindef(\core1),
		Pbindef(\core2),
	    // Ppar([Pbindef(\core1), Pbindef(\core2)])
	    Ptpar([
		  0.0, Pbindef(\core1),
		  1.3, Pbindef(\core2)
	    ]);
], 1).play(~clk1);
)







