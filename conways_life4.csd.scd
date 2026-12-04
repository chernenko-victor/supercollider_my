// =====================================================================
// 1. ИНИЦИАЛИЗАЦИЯ И СИНТЕЗАТОР SPECTRUM MASK
// =====================================================================

(
// Создаем 32 управляющие шины для плавного тембрального морфинга
~controlBuses = Bus.control(s, 32);

SynthDef(\spectralLife, { |out = 0, bus, amp = 0.5, morphTime = 0.4|
    var noise, filters, specChannels;
	var sound;

    // Источник звука — белый шум, содержащий все частоты
    noise = WhiteNoise.ar(0.15);

    // Читаем 32 маскирующих значения из шин управления
    specChannels = In.kr(bus, 32);

    // Применяем плавное перетекание (морфинг) к маске прямо на сервере!
    specChannels = Lag.kr(specChannels, morphTime);

    // Собираем банк полосовых резонансных фильтров (BPF)
    filters = Array.fill(32, { |i|
        var freq, bandWidth, filteredSignal;

        // Распределяем частоты экспоненциально от 80 Гц до 12 000 Гц
        freq = (i).linexp(0, 31, 80, 12000);
        bandWidth = freq * 0.04; // Очень узкие полосы для явного эффекта эквалайзера

        // Фильтруем шум на этой частоте
        filteredSignal = BPF.ar(noise, freq, bandWidth / freq);

        // Умножаем отфильтрованную полосу на сглаженное значение из маски (0.0 ... 1.0)
        filteredSignal * specChannels[i];
    });

    // Суммируем все полосы, делаем легкий лимитер, чтобы избежать перегрузки
    sound = Mix.new(filters) * amp;
    sound = LeakDC.ar(sound).clip2(0.8);

    // Расширяем моно-сигнал в стерео с небольшим пространственным ревером
    sound = Pan2.ar(sound, 0.0);
    sound = sound + FreeVerb2.ar(sound[0], sound[1], mix: 0.25, room: 0.6);

    Out.ar(out, sound);
}).add;
)

// =====================================================================
// 2. ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ ИГРЫ (Остаются прежними)
// =====================================================================
(
~nextGeneration = { |grid|
    var numRows = grid.size, numCols = grid[0].size;
    var nextGrid = Array.fill(numRows, { Array.fill(numCols, 0) });
    var births = 0, deaths = 0;

    numRows.do { |r|
        numCols.do { |c|
            var liveNeighbors = 0;
            var currentState = grid[r][c];

            (-1..1).do { |i|
                (-1..1).do { |j|
                    if ((i != 0) or: { j != 0 }) {
                        liveNeighbors = liveNeighbors + grid[(r + i) % numRows][(c + j) % numCols];
                    };
                };
            };

            if (currentState == 1) {
                if ((liveNeighbors == 2) or: { liveNeighbors == 3 }) {
                    nextGrid[r][c] = 1;
                } {
                    nextGrid[r][c] = 0;
                    deaths = deaths + 1;
                };
            } {
                if (liveNeighbors == 3) {
                    nextGrid[r][c] = 1;
                    births = births + 1;
                } {
                    nextGrid[r][c] = 0;
                };
            };
        };
    };
    [nextGrid, births, deaths];
};

~randomGrid = { |rows, cols, density = 0.25|
    Array.fill(rows, { Array.fill(cols, { if(density.coin, { 1 }, { 0 }) }) });
};

~printGrid = { |grid|
    var output = "";
    grid.do { |row| row.do { |cell| output = output ++ if(cell == 1, { "■ " }, { ". " }) }; output = output ++ "\n" };
    output.postln;
};
)

// =====================================================================
// 3. ЗАПУСК СПЕКТРАЛЬНОГО МОРФИНГА
// =====================================================================
(
fork {
    var numRows = 16, numCols = 16;
    var myGrid = ~randomGrid.(numRows, numCols, 0.26);
    var result, flatGrid, mask32, spectralSynth;

    // Интервал эволюции (генерации)
    var generationDuration = 3.5;
    var staticCounter = 0;

    // Включаем ОДИН непрерывно работающий спектральный синтезатор
    // Передаем ему индекс нашей первой контрольной шины
    spectralSynth = Synth(\spectralLife, [\bus, ~controlBuses.index, \morphTime, generationDuration * 0.8, \amp, 0.6]);

    "--- Старт спектрального морфинга шума ---".postln;

    inf.do { |generation|
        var liveCells = 0;
        var activity = 0;

        // 1. Получаем одномерный массив (256 элементов)
        flatGrid = myGrid.flat;
        liveCells = flatGrid.sum;

        // 2. Сжимаем 256 элементов матрицы в 32 частотных канала.
        // Мы разбиваем массив на группы по 8 элементов и считаем среднее арифметическое.
        // Результат для каждого канала будет плавной величиной от 0.0 (тишина в полосе) до 1.0 (максимум шума).
        mask32 = Array.fill(32, { |i|
            var chunk = flatGrid.copyRange(i * 8, (i * 8) + 7);
            (chunk.sum / chunk.size).asFloat; // Плотность «жизни» в данной спектральной полосе
        });

        // 3. Отправляем новые целевые значения на контрольные шины.
        // Благодаря Lag.kr внутри SynthDef, сервер сам плавно сдвинет старые значения к новым.
        ~controlBuses.setn(mask32);

        // Рассчитываем следующее поколение
        result = ~nextGeneration.(myGrid);
        myGrid = result[0];
        activity = result[1] + result[2];

        // Перезапуск при вымирании или глухом зацикливании
        if (activity == 0) { staticCounter = staticCounter + 1; } { staticCounter = 0; };
        if ((liveCells == 0) or: { staticCounter >= 10 }) {
            "!!! МОРФИНГ ЗАВЕРШЕН. СБРОС И РЕГЕНЕРАЦИЯ МАСКИ !!!".postln;
            myGrid = ~randomGrid.(numRows, numCols, 0.28);
            staticCounter = 0;
            0.3.wait;
        };

        // Печать логов
        (
            "Поколение: " ++ (generation + 1) ++
            " | Живых ячеек: " ++ liveCells ++
            " | Активность спектра: " ++ activity
        ).postln;
        ~printGrid.(myGrid);

        generationDuration.wait;
    };
};
)
