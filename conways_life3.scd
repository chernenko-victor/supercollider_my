// =====================================================================
// 1. ИНИЦИАЛИЗАЦИЯ И СИНТЕЗАТОР
// =====================================================================

(
// Создаем буфер нужного размера для табличной волны.
// Для Osc.ar размер буфера должен быть степенью двойки. 16x16 = 256 значений.
// Формат Wavetable в SuperCollider удваивает этот размер (256 * 2 = 512).
~waveBuffer = Buffer.alloc(s, 512, 1);

SynthDef(\wavetableLife, { |out = 0, bufnum, freq = 110, amp = 0.15, release = 0.3|
    var osc, env;

    // Плавная огибающая для каждого шага поколения, чтобы сгладить момент смены волны
    env = EnvGen.ar(Env.linen(0.02, release - 0.04, 0.02), doneAction: 2);

    // Считываем форму волны из нашего динамического буфера
    osc = Osc.ar(bufnum, freq);

    // Пропустим через мягкий фильтр, чтобы убрать излишний ультразвуковой песок
    osc = LPF.ar(osc, 8000);

    Out.ar(out, Pan2.ar(osc * env * amp, 0.0));
}).add;
)

// =====================================================================
// 2. ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ ИГРЫ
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
// 3. ИСПРАВЛЕННЫЙ ЗАПУСК ЦИКЛА СИНТЕЗА И СИМУЛЯЦИИ
// =====================================================================
(
fork {
    var numRows = 16, numCols = 16;
    var myGrid = ~randomGrid.(numRows, numCols, 0.28);
    var result, flatGrid, signal, wavetableSignal;

    var generationDuration = 0.25;
    var staticCounter = 0;

    "--- Старт таблично-волновой сонификации ---".postln;

    inf.do { |generation|
        var liveCells = 0;
        var activity = 0;

        // 1. Превращаем двумерную матрицу в одномерный массив (256 элементов)
        flatGrid = myGrid.flat;
        liveCells = flatGrid.sum;

        // 2. Нормализуем значения от -1.0 до 1.0 и ГАРАНТИРОВАННО переводим в Float
        flatGrid = flatGrid.collect { |cell|
            if(cell == 1, { 1.0 }, { -1.0 }).asFloat
        };

        // 3. Безопасно создаем Signal и конвертируем в формат Wavetable
        signal = Signal.newFrom(flatGrid);
        wavetableSignal = signal.asWavetable;

        // 4. Загружаем форму волны в буфер сервера звука
        ~waveBuffer.loadCollection(wavetableSignal);

        // Рассчитываем следующее поколение
        result = ~nextGeneration.(myGrid);
        myGrid = result[0];
        activity = result[1] + result[2];

        // Проверка на зацикливание
        if (activity == 0) { staticCounter = staticCounter + 1; } { staticCounter = 0; };
        if ((liveCells == 0) or: { staticCounter >= 8 }) {
            "!!! ПОЛЕ СТАБИЛИЗИРОВАЛОСЬ / ВЫМЕРЛО. РЕГЕНЕРАЦИЯ !!!".postln;
            myGrid = ~randomGrid.(numRows, numCols, 0.33);
            staticCounter = 0;
            0.2.wait;
        };

        // 5. Запускаем синтезатор с текущей формой волны
        Synth(\wavetableLife, [
            \bufnum, ~waveBuffer.bufnum,
            // Масштабируем количество клеток в красивый музыкальный шаг (по нотам)
            \freq, (liveCells.linlin(0, 80, 36, 55).asInteger).midicps,
            \release, generationDuration,
            \amp, 0.15
        ]);

        // Логирование в консоль
        (
            "Поколение: " ++ (generation + 1) ++
            " | Живых клеток: " ++ liveCells ++
            " | Изменений: " ++ activity
        ).postln;
        ~printGrid.(myGrid);

        generationDuration.wait;
    };
};
)
