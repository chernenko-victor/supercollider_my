// =====================================================================
// 1. СИНТЕЗАТОР: Эмбиент-пэд с динамическим FM, фильтрацией и дисторшном
// =====================================================================
(
SynthDef(\ambientLife, { |
    out = 0,
    freq = 60,       // Базовая частота пэда (на базе центра масс Y)
    cutoff = 400,    // Частота среза фильтра (на базе количества клеток)
    fmIndex = 1,     // Индекс модуляции (на базе динамики рождений/смертей)
    pan = 0.0,       // Панорама (на базе центра масс X)
    amp = 0.2
|
    var mod, car, filter, dist, sound;

    // Сглаживание входящих параметров, чтобы избежать щелчков при обновлении
    var fLag = Lag.kr(freq, 0.3);
    var cLag = Lag.kr(cutoff, 0.4).clip(40, 10000);
    var iLag = Lag.kr(fmIndex, 0.3);
    var pLag = Lag.kr(pan, 0.5);

    // FM-генератор: богатый низкий тон с модуляцией
    mod = SinOsc.ar(fLag * 0.5) * fLag * iLag;
    car = Saw.ar(fLag + mod) + Pulse.ar(fLag * 1.5 + (mod * 0.2), 0.5);

    // Резонансный lowpass-фильтр, управляемый яркостью популяции
    filter = RLPF.ar(car, cLag, 0.3);

    // Мягкий дисторшн (насыщение), зависящий от бурной активности клеток
    dist = (filter * (1 + (iLag * 0.5))).tanh;

    // Финальное стерео-панорамирование
    sound = Pan2.ar(dist * amp, pLag);

    // Добавим немного пространственного ревера для эмбиент-атмосферы
    sound = sound + FreeVerb2.ar(sound[0], sound[1], mix: 0.4, room: 0.8, damp: 0.5);

    Out.ar(out, sound);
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
                    deaths = deaths + 1; // Клетка умерла
                };
            } {
                if (liveNeighbors == 3) {
                    nextGrid[r][c] = 1;
                    births = births + 1; // Родилась новая клетка
                } {
                    nextGrid[r][c] = 0;
                };
            };
        };
    };
    // Возвращаем новое поле, а также информацию о рождениях и смертях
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
// 3. ЗАПУСК ЭМБИЕНТ-СИМУЛЯЦИИ
// =====================================================================
(
fork {
    var numRows = 16, numCols = 16;
    var maxCells = numRows * numCols;
    var myGrid = ~randomGrid.(numRows, numCols, 0.3); // Заполнение 30%
    var synth, result;

    // Интервал между поколениями (длинный шаг для плавного эмбиента)
    var generationDuration = 0.8;

    // Запускаем ОДИН тянущийся синтезатор
    synth = Synth(\ambientLife);

    "--- Старт эмбиентной сонификации ---".postln;
    ~printGrid.(myGrid);

    inf.do { |generation|
        var liveCells = 0;
        var sumX = 0, sumY = 0;
        var centerX = 0.5, centerY = 0.5;
        var births = 0, deaths = 0;
        var activity = 0;
		var currentCutoff, currentPan, currentFreq, currentFM;

        // --- МАКРО-АНАЛИЗ ТЕКУЩЕГО ПОЛЯ ---
        numRows.do { |r|
            numCols.do { |c|
                if (myGrid[r][c] == 1) {
                    liveCells = liveCells + 1;
                    sumX = sumX + c;
                    sumY = sumY + r;
                };
            };
        };

        // Вычисляем центр масс (от 0.0 до 1.0)
        if (liveCells > 0) {
            centerX = (sumX / liveCells) / (numCols - 1);
            centerY = (sumY / liveCells) / (numRows - 1);
        };

        // Рассчитываем следующее поколение и получаем данные о динамике
        result = ~nextGeneration.(myGrid);
        myGrid = result[0];
        births = result[1];
        deaths = result[2];

        // Активность системы: сумма изменений (насколько бурно идет мутация)
        activity = births + deaths;

        // --- ОТОБРАЖЕНИЕ ПАРАМЕТРОВ В КОНСОЛЬ ---
        (
            "Поколение: " ++ (generation + 1) ++
            " | Живых клеток: " ++ liveCells ++
            " | Центр Масс (X, Y): (" ++ centerX.round(0.01) ++ ", " ++ centerY.round(0.01) ++ ")" ++
            " | Активность (рождения+смерти): " ++ activity
        ).postln;
        ~printGrid.(myGrid);

        // --- МАППИНГ НА СИНТЕЗАТОР ---
        // 1. Количество клеток -> Частота среза фильтра (больше жизни = ярче звук)
        // Масштабируем процент живых клеток в диапазон 150 Гц - 2500 Гц
        currentCutoff = (liveCells / maxCells).linexp(0.0, 1.0, 150, 2500);

        // 2. Центр масс X -> Панорама (лево/право, от -0.8 до +0.8)
        currentPan = (centerX * 1.6) - 0.8;

        // 3. Центр масс Y -> Базовая высота тона (от До большой октавы до До малой октавы)
        // Инвертируем, чтобы скопления внизу давали более низкий бас
        currentFreq = (1.0 - centerY).linlin(0.0, 1.0, 36, 48).midicps;

        // 4. Активность (динамика) -> FM Индекс и Дисторшн (хаос = грязный, агрессивный звук)
        // Нормализуем активность относительно размера поля
        currentFM = (activity / maxCells).linlin(0.0, 0.15, 0.2, 8.0);

        // Если все вымерли — плавно уводим громкость и фильтр вниз
        if (liveCells == 0) {
            currentCutoff = 40;
            currentFM = 0;
        };

        // Отправляем новые макро-параметры в запущенный синтезатор
        synth.set(
            \freq, currentFreq,
            \cutoff, currentCutoff,
            \fmIndex, currentFM,
            \pan, currentPan
        );

        generationDuration.wait;
    };
};
)

====================================

// =====================================================================
// 3. ВАРЬИРУЕМЫЙ ЗАПУСК: МАКСИМАЛЬНАЯ ОТЗЫВЧИВОСТЬ И ДИНАМИКА
// =====================================================================
(
fork {
    var numRows = 16, numCols = 16;
    var maxCells = numRows * numCols;
    var myGrid = ~randomGrid.(numRows, numCols, 0.28);
    var synth, result;

    var generationDuration = 0.5; // Чуть быстрее для лучшего ощущения отклика
    var staticCounter = 0;
	var currentCutoff, currentAmp, currentPan, currentFreq, currentFM;

    synth = Synth(\ambientLife);

    "--- Старт отзывчивой эмбиентной сонификации ---".postln;
    ~printGrid.(myGrid);

    inf.do { |generation|
        var liveCells = 0;
        var sumX = 0, sumY = 0;
        var centerX = 0.5, centerY = 0.5;
        var births = 0, deaths = 0;
        var activity = 0;

        numRows.do { |r|
            numCols.do { |c|
                if (myGrid[r][c] == 1) {
                    liveCells = liveCells + 1;
                    sumX = sumX + c;
                    sumY = sumY + r;
                };
            };
        };

        if (liveCells > 0) {
            centerX = (sumX / liveCells) / (numCols - 1);
            centerY = (sumY / liveCells) / (numRows - 1);
        };

        result = ~nextGeneration.(myGrid);
        myGrid = result[0];
        births = result[1];
        deaths = result[2];

        activity = births + deaths;

        if (activity == 0) { staticCounter = staticCounter + 1; } { staticCounter = 0; };

        // Перезапуск только если совсем вымерли или глухо зависли на 6 шагов
        if ((liveCells == 0) or: { staticCounter >= 6 }) {
            "!!! РЕГЕНЕРАЦИЯ ПОЛЯ !!!".postln;
            myGrid = ~randomGrid.(numRows, numCols, 0.3);
            staticCounter = 0;
            0.4.wait;
        };

        // --- НОВЫЙ ДИНАМИЧЕСКИЙ МАППИНГ ---

        // 1. Фильтр теперь зависит от АКТИВНОСТИ (births + deaths).
        // Если на поле идет перестроение, фильтр резко открывается (вплоть до 4 кГц).
        // Мы ожидаем, что активная фаза — это изменение от 2 до 40 клеток (более реальный диапазон).
        currentCutoff = activity.linexp(0, 40, 200, 4000).clip(150, 5000);

        // 2. Громкость пэда мягко дышит в зависимости от количества живых клеток.
        // Ограничиваем диапазон: даже если клеток мало (например, 15), звук не пропадает, а просто затихает.
        currentAmp = liveCells.linlin(5, 60, 0.08, 0.35).clip(0.05, 0.4);

        // 3. Центр масс X -> Панорама (делаем более чуткой к краям)
        currentPan = (centerX * 2.0) - 1.0;

        // 4. Центр масс Y -> Высота тона.
        // Расширяем диапазон до двух октав (MIDI ноты 36-60), чтобы движение по вертикали было очевидным.
        currentFreq = (1.0 - centerY).linlin(0.1, 0.9, 36, 60).midicps;

        // 5. FM Индекс (грязь/насыщение) привязываем к количеству НОВЫХ рождений
        currentFM = births.linlin(0, 15, 0.2, 6.0);

        // Отправка в синтезатор
        synth.set(
            \freq, currentFreq,
            \cutoff, currentCutoff,
            \fmIndex, currentFM,
            \pan, currentPan,
            \amp, currentAmp
        );

		// Логирование параметров в Post Window для сверки ухом
        (
            "Шаг: " ++ (generation + 1) ++
            " | Живых: " ++ liveCells ++
            " | Изменений: " ++ activity ++
            " | Фильтр (Гц): " ++ currentCutoff.round ++
            " | Нота Гц: " ++ currentFreq.round
        ).postln;

		// --- ОТОБРАЖЕНИЕ ПАРАМЕТРОВ В КОНСОЛЬ ---
        (
            "Поколение: " ++ (generation + 1) ++
            " | Живых клеток: " ++ liveCells ++
            " | Центр Масс (X, Y): (" ++ centerX.round(0.01) ++ ", " ++ centerY.round(0.01) ++ ")" ++
            " | Активность (рождения+смерти): " ++ activity
        ).postln;
        ~printGrid.(myGrid);

        generationDuration.wait;
    };
};
)
