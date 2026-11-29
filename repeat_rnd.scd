// ====================================================
//
// повторение с накоплением "усталости"
//
// ====================================================

(
var candidates = [0, 2, 4, 7, 9];
var current = candidates.choose;
var repeats = 0;
var baseKeepProb = 0.85;
var decay = 0.55;

var nextVal = {
    var keepProb = baseKeepProb * (decay ** repeats);
    if (keepProb.coin) {
        repeats = repeats + 1;
    } {
        current = candidates.reject({ |x| x == current }).choose;
        repeats = 0;
    };
    current;
};

Pbind(
    \scale, Scale.minor,
    \degree, Pfunc(nextVal),
    \dur, 0.2
).play;
)


// ====================================================
//
// то же с весами
//
// ====================================================

(
var candidates = [0,   2,   4,   7,   9];
// Базовые веса для каждого кандидата (например, 0 и 7 выпадают чаще)
var weights = [0.4, 0.1, 0.1, 0.3, 0.1];

// ИСПРАВЛЕНО: выбираем индекс из диапазона [0..4] на основе массива весов
var currentIdx = (0..(candidates.size - 1)).wchoose(weights);
var current = candidates[currentIdx];
var repeats = 0;
var baseKeepProb = 0.85;
var decay = 0.55;

var nextVal = {
    var keepProb = baseKeepProb * (decay ** repeats);
    if (keepProb.coin) {
        repeats = repeats + 1;
    } {
        // 1. Находим индексы всех элементов, кроме текущего
        var availableIndices = (0..(candidates.size - 1)).reject({ |idx| idx == currentIdx });
        // 2. Берем базовые веса только для доступных элементов
        var filteredWeights = weights[availableIndices];

        // 3. ИСПРАВЛЕНО: выбираем из доступных ИНДЕКСОВ, передавая нормализованные веса внутрь wchoose
        var chosenIdxInFiltered = availableIndices.wchoose(filteredWeights.normalizeSum);

        // 4. Переводим локальный индекс обратно в глобальный индекс массива candidates
        // (Теперь chosenIdxInFiltered — это уже глобальный индекс, так как мы выбирали из availableIndices)
        currentIdx = chosenIdxInFiltered;
        current = candidates[currentIdx];
        repeats = 0;
    };
    current;
};

Pbind(
    \scale, Scale.minor,
    \degree, Pfunc(nextVal),
    \dur, 0.2
).play;
)


// ====================================================
//
// инкапсуляция
//
// ====================================================

(
~makeRepeatRndPattern = { |candidates, weights, baseKeepProb = 0.85, decay = 0.55|
    Prout({
        var currentIdx = (0..(candidates.size - 1)).wchoose(weights);
        var repeats = 0;
        var keepProb, availableIndices, filteredWeights, chosenIdx;

        loop {
            // Выдаем текущего кандидата во внешний поток Pbind
            candidates[currentIdx].yield;

            // Считаем вероятность удержания ноты на следующий шаг
            keepProb = baseKeepProb * (decay ** repeats);

            if (keepProb.coin) {
                // Оставляем тот же индекс, увеличиваем счетчик повторов
                repeats = repeats + 1;
            } {
                // Выбираем новый индекс
                availableIndices = (0..(candidates.size - 1)).reject({ |idx| idx == currentIdx });
                filteredWeights = weights[availableIndices].normalizeSum;

                // Выбираем из доступных индексов на основе отфильтрованных весов
                currentIdx = availableIndices.wchoose(filteredWeights);
                repeats = 0;
            };
        }
    });
};
)

(
// Музыкальный паттерн
Pbind(
    \scale, Scale.minor,
    \degree, ~makeRepeatRndPattern.([0, 2, 4, 7, 9], [0.4, 0.1, 0.1, 0.3, 0.1]),
    \dur, 0.2
).play;
)

// два голоса

(
Ppar([
    Pbind(\degree, ~makeRepeatRndPattern.([0, 2, 4], [0.6, 0.2, 0.2]), \dur, 0.2),
    Pbind(\degree, ~makeRepeatRndPattern.([7, 9, 11], [0.1, 0.8, 0.1]), \dur, 0.4)
]).play;
)


// ====================================================
//
// то же с Марковской цепью
//
// ====================================================

(
// Кандидаты (индексы: 0, 1, 2, 3, 4)
var candidates = [0, 2, 4, 7, 9];

// Матрица переходов (размер 5х5)
var transitionMatrix = [
    [0.0, 0.4, 0.1, 0.5, 0.0], // Из 0 чаще всего идем в 2 или 7
    [0.2, 0.0, 0.6, 0.0, 0.2], // Из 2 чаще всего идем в 4
    [0.1, 0.1, 0.0, 0.1, 0.7], // Из 4 чаще всего идем в 9
    [0.8, 0.0, 0.1, 0.0, 0.1], // Из 7 чаще всего возвращаемся в 0
    [0.3, 0.1, 0.3, 0.3, 0.0]  // Из 9 вероятности распределены почти поровну
];

// Стартовое состояние (выбираем случайный начальный индекс)
var currentIdx = (0..(candidates.size - 1)).choose;
var current    = candidates[currentIdx];

var repeats = 0;
var baseKeepProb = 0.85;
var decay = 0.55;

var nextVal = {
    var keepProb = baseKeepProb * (decay ** repeats);

    if (keepProb.coin) {
        // Удерживаем текущую ноту
        repeats = repeats + 1;
    } {
        // Переходим на новую ноту на основе матрицы переходов
        var currentWeights = transitionMatrix[currentIdx];
        var availableIndices = (0..(candidates.size - 1)).reject({ |idx| idx == currentIdx });
        var filteredWeights = currentWeights[availableIndices];

        // Защита: если все веса перехода равны 0, даем им равные шансы
        if (filteredWeights.sum == 0) {
            filteredWeights = Array.fill(filteredWeights.size, { 1 });
        };

        // ИСПРАВЛЕНО: wchoose вызывается у доступных ИНДЕКСОВ, а веса передаются внутрь
        currentIdx = availableIndices.wchoose(filteredWeights.normalizeSum);
        current = candidates[currentIdx];

        // Сбрасываем счетчик повторов для новой ноты
        repeats = 0;
    };
    current;
};

Pbind(
    \scale, Scale.minor,
    \degree, Pfunc(nextVal),
    \dur, 0.2
).play;
)


// ====================================================
//
// То же в pattern-стиле
//
// ====================================================

(
~makeMarkovRepeatPattern = { |candidates, transitionMatrix, baseKeepProb = 0.85, decay = 0.55|
    Prout({
        var currentIdx = (0..(candidates.size - 1)).choose;
        var repeats = 0;
        var currentWeights, availableIndices, filteredWeights, keepProb;

        loop {
            // 1. Выдаем текущую ноту во внешний поток Pbind
            candidates[currentIdx].yield;

            // 2. Рассчитываем вероятность удержания ноты
            keepProb = baseKeepProb * (decay ** repeats);

            if (keepProb.coin) {
                // Удерживаем текущую ноту, увеличиваем счетчик
                repeats = repeats + 1;
            } {
                // Переходим на новую ноту на основе матрицы
                currentWeights = transitionMatrix[currentIdx];
                availableIndices = (0..(candidates.size - 1)).reject({ |idx| idx == currentIdx });
                filteredWeights = currentWeights[availableIndices];

                // Защита от нулевых весов (NaN)
                if (filteredWeights.sum == 0) {
                    filteredWeights = Array.fill(filteredWeights.size, { 1 });
                };

                // Делаем взвешенный выбор следующего индекса
                currentIdx = availableIndices.wchoose(filteredWeights.normalizeSum);
                repeats = 0;
            };
        }
    });
};
)

(
// --- Параметры для генерации ---
~candidates = [0, 2, 4, 7, 9];

~matrix = [
    [0.0, 0.4, 0.1, 0.5, 0.0],
    [0.2, 0.0, 0.6, 0.0, 0.2],
    [0.1, 0.1, 0.0, 0.1, 0.7],
    [0.8, 0.0, 0.1, 0.0, 0.1],
    [0.3, 0.1, 0.3, 0.3, 0.0]
];

// --- Воспроизведение паттерна ---
Pbind(
    \scale, Scale.minor,
    \degree, ~makeMarkovRepeatPattern.(~candidates, ~matrix, baseKeepProb: 0.9, decay: 0.5),
    \dur, 0.2
).play;
)


// ====================================================
//
// то же С индивидуальными показателями затухания
//
// ====================================================

(
// Кандидаты (индексы: 0, 1, 2, 3, 4)
var candidates = [0, 2, 4, 7, 9];

// 1. Индивидуальные параметры затухания для каждой ноты
var baseKeepProbs = [0.95, 0.80, 0.85, 0.90, 0.50];
var decays        = [0.85, 0.55, 0.60, 0.75, 0.30];

// 2. Матрица переходов (размер 5х5)
var transitionMatrix = [
    [0.0, 0.4, 0.1, 0.5, 0.0],
    [0.2, 0.0, 0.6, 0.0, 0.2],
    [0.1, 0.1, 0.0, 0.1, 0.7],
    [0.8, 0.0, 0.1, 0.0, 0.1],
    [0.3, 0.1, 0.3, 0.3, 0.0]
];

// Стартовое состояние
var currentIdx = (0..(candidates.size - 1)).choose;
var current    = candidates[currentIdx];
var repeats    = 0;

var nextVal = {
    // Динамически берем параметры удержания для ТЕКУЩЕГО индекса ноты
    var currentBaseKeepProb = baseKeepProbs[currentIdx];
    var currentDecay        = decays[currentIdx];

    // Расчет вероятности повтора с учетом индивидуальных настроек ноты
    var keepProb = currentBaseKeepProb * (currentDecay ** repeats);

    if (keepProb.coin) {
        // Удерживаем текущую ноту
        repeats = repeats + 1;
    } {
        // Переходим на новую ноту на основе матрицы переходов
        var currentWeights = transitionMatrix[currentIdx];
        var availableIndices = (0..(candidates.size - 1)).reject({ |idx| idx == currentIdx });
        var filteredWeights = currentWeights[availableIndices];

        // Защита от деления на ноль (NaN)
        if (filteredWeights.sum == 0) {
            filteredWeights = Array.fill(filteredWeights.size, { 1 });
        };

        // ИСПРАВЛЕНО: выбираем напрямую из доступных глобальных индексов
        currentIdx = availableIndices.wchoose(filteredWeights.normalizeSum);
        current = candidates[currentIdx];

        // Сбрасываем счетчик повторов для новой ноты
        repeats = 0;
    };
    current;
};

Pbind(
    \scale, Scale.minor,
    \degree, Pfunc(nextVal),
    \dur, 0.2
).play;
)

// То же в pattern-стиле

(
~makeMarkovAdvancedPattern = { |candidates, transitionMatrix, baseKeepProbs, decays|
    Prout({
        var currentIdx = (0..(candidates.size - 1)).choose;
        var repeats = 0;
        var currentBaseKeepProb, currentDecay, keepProb;
        var currentWeights, availableIndices, filteredWeights;

        loop {
            // 1. Возвращаем текущую ноту в Pbind
            candidates[currentIdx].yield;

            // 2. Извлекаем индивидуальные параметры удержания для текущей ноты
            currentBaseKeepProb = baseKeepProbs[currentIdx];
            currentDecay = decays[currentIdx];

            // 3. Считаем вероятность остаться на этой же ноте
            keepProb = currentBaseKeepProb * (currentDecay ** repeats);

            if (keepProb.coin) {
                // Удерживаем ноту, увеличиваем счетчик итераций
                repeats = repeats + 1;
            } {
                // Выбираем следующую марковскую ноту
                currentWeights = transitionMatrix[currentIdx];
                availableIndices = (0..(candidates.size - 1)).reject({ |idx| idx == currentIdx });
                filteredWeights = currentWeights[availableIndices];

                if (filteredWeights.sum == 0) {
                    filteredWeights = Array.fill(filteredWeights.size, { 1 });
                };

                // Взвешенный случайный выбор глобального индекса
                currentIdx = availableIndices.wchoose(filteredWeights.normalizeSum);
                repeats = 0;
            };
        }
    });
};
)

(
// --- Исходные данные ---
~candidates = [0, 2, 4, 7, 9];
~matrix = [
    [0.0, 0.4, 0.1, 0.5, 0.0],
    [0.2, 0.0, 0.6, 0.0, 0.2],
    [0.1, 0.1, 0.0, 0.1, 0.7],
    [0.8, 0.0, 0.1, 0.0, 0.1],
    [0.3, 0.1, 0.3, 0.3, 0.0]
];
~probs  = [0.95, 0.80, 0.85, 0.90, 0.50];
~decays = [0.85, 0.55, 0.60, 0.75, 0.30];

// --- Воспроизведение паттерна ---
Pbind(
    \scale, Scale.minor,
    \degree, ~makeMarkovAdvancedPattern.(~candidates, ~matrix, ~probs, ~decays),
    \dur, 0.2
).play;
)



// Синхронизация ритма с высотой тона

(
// Кандидаты (индексы: 0, 1, 2, 3, 4)
var candidates =;

// 1. Индивидуальные параметры удержания ноты
var baseKeepProbs = [0.95, 0.80, 0.85, 0.90, 0.50];
var decays        = [0.85, 0.55, 0.60, 0.75, 0.30];

// 2. Индивидуальные длительности для каждой ноты (в секундах/долях):
// Нота 0 (Тоника) и 7 (Квинта) звучат дольше (четвертные — 0.4)
// Ноты 2, 4, 9 — короткие проходящие (восьмые и шестнадцатые — 0.2 и 0.1)
var durs          = [0.4, 0.2, 0.2, 0.4, 0.1];

// 3. Матрица переходов
var transitionMatrix = [
    [0.0, 0.4, 0.1, 0.5, 0.0],
    [0.2, 0.0, 0.6, 0.0, 0.2],
    [0.1, 0.1, 0.0, 0.1, 0.7],
    [0.8, 0.0, 0.1, 0.0, 0.1],
    [0.3, 0.1, 0.3, 0.3, 0.0]
];

// Стартовое состояние
var currentIdx = (0..(candidates.size - 1)).choose;
var current    = candidates[currentIdx];
var repeats    = 0;

var nextEvent = {
    var currentBaseKeepProb = baseKeepProbs[currentIdx];
    var currentDecay        = decays[currentIdx];
    var keepProb            = currentBaseKeepProb * (currentDecay ** repeats);

    if (keepProb.coin) {
        repeats = repeats + 1;
    } {
        var currentWeights = transitionMatrix[currentIdx];
        var availableIndices = (0..(candidates.size - 1)).reject({ |idx| idx == currentIdx });
        var filteredWeights = currentWeights[availableIndices];
        var chosenIdxInFiltered = filteredWeights.normalizeSum.wchoose;

        currentIdx = availableIndices[chosenIdxInFiltered];
        current = candidates[currentIdx];
        repeats = 0;
    };

    // Возвращаем событие с жестко связанными высотой тона и длительностью
    (
        degree: current,
        dur: durs[currentIdx]
    );
};

// Используем Pchain (<>), чтобы внедрить сгенерированные пары (degree, dur) в Pbind
p = (
    Pbind(
        \scale, Scale.minor,
        \sustain, Pkey(\dur) * 0.9 // Длина звука подстраивается под длительность ноты
    ) <> Pfunc(nextEvent)
).play;
)

// Остановить воспроизведение:
p.stop;


// взвешенный ритм для каждой ноты

(
// Кандидаты (индексы: 0, 1, 2, 3, 4)
var candidates =;

// 1. Индивидуальные параметры удержания ноты
var baseKeepProbs = [0.95, 0.80, 0.85, 0.90, 0.50];
var decays        = [0.85, 0.55, 0.60, 0.75, 0.30];

// 2. Взвешенные списки длительностей для каждой ноты:
// Каждый элемент — это словарь с массивом доступных длительностей (\values) и их весами (\weights)
var rhythmMenu = [
    // Нота 0 (Тоника): предпочитает долгие или средние длительности
    (values: [0.4, 0.8, 0.2], weights: [0.5, 0.4, 0.1]),

    // Нота 2: в основном быстрая, изредка средняя
    (values: [0.2, 0.1, 0.4], weights: [0.6, 0.3, 0.1]),

    // Нота 4: равномерно быстрая
    (values: [0.2, 0.1],      weights: [0.5, 0.5]),

    // Нота 7 (Квинта): любит долгие остановки или пунктир
    (values: [0.4, 0.8, 0.1], weights: [0.4, 0.5, 0.1]),

    // Нота 9 (Неустойчивая): супер-быстрая проходящая
    (values: [0.1, 0.05],     weights: [0.8, 0.2])
];

// 3. Матрица переходов
var transitionMatrix = [
    [0.0, 0.4, 0.1, 0.5, 0.0],
    [0.2, 0.0, 0.6, 0.0, 0.2],
    [0.1, 0.1, 0.0, 0.1, 0.7],
    [0.8, 0.0, 0.1, 0.0, 0.1],
    [0.3, 0.1, 0.3, 0.3, 0.0]
];

// Стартовое состояние
var currentIdx = (0..(candidates.size - 1)).choose;
var current    = candidates[currentIdx];
var repeats    = 0;

var nextEvent = {
    var currentBaseKeepProb = baseKeepProbs[currentIdx];
    var currentDecay        = decays[currentIdx];
    var keepProb            = currentBaseKeepProb * (currentDecay ** repeats);
    var chosenDur;

    if (keepProb.coin) {
        repeats = repeats + 1;
    } {
        var currentWeights = transitionMatrix[currentIdx];
        var availableIndices = (0..(candidates.size - 1)).reject({ |idx| idx == currentIdx });
        var filteredWeights = currentWeights[availableIndices];
        var chosenIdxInFiltered = filteredWeights.normalizeSum.wchoose;

        currentIdx = availableIndices[chosenIdxInFiltered];
        current = candidates[currentIdx];
        repeats = 0;
    };

    // Выбираем случайную длительность на основе ритмического меню для ТЕКУЩЕЙ ноты
    chosenDur = rhythmMenu[currentIdx][\values].wchoose(
        rhythmMenu[currentIdx][\weights].normalizeSum
    );

    // Возвращаем событие
    (
        degree: current,
        dur: chosenDur
    );
};

// Запуск паттерна
p = (
    Pbind(
        \scale, Scale.minor,
        \sustain, Pkey(\dur) * 0.85
    ) <> Pfunc(nextEvent)
).play;
)

// Остановить воспроизведение:
p.stop;


// управление громкостью

