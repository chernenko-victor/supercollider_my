(
SynthDef(\iceBubble, {
    arg out=0, amp=0.6, pan=0.0;
    var env, freqEnv, sine, click, audio;

    // 1. Огибающая громкости: быстрый взрыв и затухание
    env = EnvGen.ar(Env.perc(0.001, 0.15, curve: -4), doneAction: 2);

    // 2. Огибающая частоты: ключевой элемент звука пузырька.
    // Частота резко идет вверх (например, от 400 Гц до 900 Гц).
    freqEnv = EnvGen.ar(Env([400, 900], [0.12], curve: \exp));

    // 3. Тело пузырька (синусоида с изменяющейся частотой)
    sine = SinOsc.ar(freqEnv) * env;

    // 4. Щелчок в момент схлопывания на поверхности
    click = Impulse.ar(0.001) * EnvGen.ar(Env.perc(0.001, 0.005)) * 0.5;

    // Собираем вместе, панорамируем и регулируем общую громкость
    audio = Pan2.ar(sine + click, pan, amp);
    Out.ar(out, audio);
}).add;
)

// Тест одиночного пузырька:
Synth(\iceBubble);

// Эффект поднимающейся цепочки пузырьков (выполните этот блок):
(
Routine({
    15.do {
        // Каждый следующий пузырек чуть выше по частоте и тише
        Synth(\iceBubble, [\amp, rrand(0.3, 0.6), \pan, rrand(-0.5, 0.5)]);
        rrand(0.05, 0.25).wait;
    };
}).play;
)

=============================

(
SynthDef(\deepMudBubble, {
    arg out=0, amp=0.5, pan=0.0;
    var env, freqEnv, noise, pop, audio;

    // 1. Огибающая основного звука
    env = EnvGen.ar(Env.perc(0.02, 0.25, curve: -2), doneAction: 2);

    // 2. Движение частоты: от низкого гула к более высокому тону перед хлопком
    freqEnv = EnvGen.ar(Env([150, 600], [0.22], curve: 4));

    // 3. Шум земли/грязи, закрученный в резонанс
    noise = BPF.ar(PinkNoise.ar(), freqEnv, rq: 0.05) * env * 4;

    // 4. Резкий финальный хлопок (высокочастотный щелчок лопающейся мембраны)
    pop = BPF.ar(PinkNoise.ar(), 1200, 0.3) * EnvGen.ar(Env.perc(0.001, 0.03, curve: -8));

    // Смешиваем глухой подъем и звонкий хлопок
    audio = Pan2.ar(noise + (pop * 0.7), pan, amp);
    Out.ar(out, audio);
}).add;
)

// Тест одиночного глубинного пузырька:
Synth(\deepMudBubble);

// Симуляция медленно булькающего источника:
(
Tdef(\swamp, {
    loop {
        Synth(\deepMudBubble, [
            \amp, rrand(0.4, 0.7),
            \pan, rrand(-0.3, 0.3)
        ]);
        rrand(0.3, 0.9).wait; // редкие, тяжелые пузыри
    }
}).play;
)

// Остановить симуляцию:
Tdef(\swamp).stop;