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
// с весами, инкапсуляция in pattern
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


(
Pbindef(\repeat_pntr__seq).clear;

Pbindef(
	\repeat_pntr__seq,
    \scale, Scale.minor,
    \degree, ~makeRepeatRndPattern.(
		[0,   2,   4,   7,   9],
		[0.4, 0.1, 0.1, 0.3, 0.1]
	),
    \dur, ~makeRepeatRndPattern.(
		[0.05, 0.1, 0.5, 2, 4, 6, 8, 12],
		[100,  80,  60,  3, 2, 5, 6, 7].normalizeSum
	),
	\legato, Pif(
		Pkey(\dur) > 0.5,
		Prand((1..12), inf) / 10,
		Prand((8..20), inf) / 10,
	),
).play;
)

Pbindef(\repeat_pntr__seq).stop;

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


// ====================================================
//
// Синхронизация ритма с высотой тона
//
// ====================================================

(
// Кандидаты (индексы: 0, 1, 2, 3, 4)
var candidates = [0, 2, 4, 7, 9];

// Базовые длительности для каждой ноты (синхронизация ритма и тона)
// Например: тоника 0 звучит долго (0.8), а неустойчивая 9 — очень быстро (0.1)
var durs          = [0.8, 0.4, 0.4, 0.6, 0.1];

var baseKeepProbs = [0.95, 0.80, 0.85, 0.90, 0.50];
var decays        = [0.85, 0.55, 0.60, 0.75, 0.30];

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
    var currentBaseKeepProb = baseKeepProbs[currentIdx];
    var currentDecay        = decays[currentIdx];
    var keepProb            = currentBaseKeepProb * (currentDecay ** repeats);

    // Переменная для хранения текущей длительности
    var currentDur = durs[currentIdx];

    if (keepProb.coin) {
        repeats = repeats + 1;
    } {
        var currentWeights = transitionMatrix[currentIdx];
        var availableIndices = (0..(candidates.size - 1)).reject({ |idx| idx == currentIdx });
        var filteredWeights = currentWeights[availableIndices];

        if (filteredWeights.sum == 0) {
            filteredWeights = Array.fill(filteredWeights.size, { 1 });
        };

        // ИСПРАВЛЕНО: Правильный вызов wchoose
        currentIdx = availableIndices.wchoose(filteredWeights.normalizeSum);
        current = candidates[currentIdx];
        repeats = 0;
    };

    // Возвращаем Event (событие) с синхронизированными параметрами
    (degree: current, dur: currentDur);
};

// Используем Pchain (<>) чтобы внедрить сгенерированное событие в поток Pbind
Pchain(
    Pbind(
		\scale, Scale.minor,
		\sustain, Pkey(\dur) * 0.9,
	),
    Pfunc(nextVal)
).play;
)


/*
// Используем Pchain (<>), чтобы внедрить сгенерированные пары (degree, dur) в Pbind
p = (
    Pbind(
        \scale, Scale.minor,
        \sustain, Pkey(\dur) * 0.9 // Длина звука подстраивается под длительность ноты
    ) <> Pfunc(nextEvent)
).play;


// Остановить воспроизведение:
p.stop;
*/


// ====================================================
//
// Синхронизация ритма с высотой тона Pattern-style
//
// ====================================================

(
~makeMarkovRhythmPattern = { |candidates, transitionMatrix, baseKeepProbs, decays, durs|
    Prout({
        var currentIdx = (0..(candidates.size - 1)).choose;
        var repeats = 0;
        var currentBaseKeepProb, currentDecay, keepProb;
        var currentWeights, availableIndices, filteredWeights;

        loop {
            // ИСПРАВЛЕНО/УЛУЧШЕНО: генерируем и отдаем сразу целое событие (Event)
            (
                degree: candidates[currentIdx],
                dur: durs[currentIdx]
            ).yield;

            // Вычисления для следующего шага
            currentBaseKeepProb = baseKeepProbs[currentIdx];
            currentDecay = decays[currentIdx];
            keepProb = currentBaseKeepProb * (currentDecay ** repeats);

            if (keepProb.coin) {
                repeats = repeats + 1;
            } {
                currentWeights = transitionMatrix[currentIdx];
                availableIndices = (0..(candidates.size - 1)).reject({ |idx| idx == currentIdx });
                filteredWeights = currentWeights[availableIndices];

                if (filteredWeights.sum == 0) {
                    filteredWeights = Array.fill(filteredWeights.size, { 1 });
                };

                currentIdx = availableIndices.wchoose(filteredWeights.normalizeSum);
                repeats = 0;
            };
        }
    });
};
)

(
// --- Данные ---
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
~durs   = [0.8, 0.4, 0.4, 0.6, 0.1]; // Синхронный ритм

// --- Запуск ---
// Обратите внимание: Pbind теперь не содержит \degree и \dur,
// так как они приходят «пакетом» из нашего марковского паттерна.
Pchain(
    Pbind(\scale, Scale.minor, \amp, 0.2),
    ~makeMarkovRhythmPattern.(
		~candidates,
		~matrix,
		~probs,
		~decays,
		~durs
	)
).play;
)


// ====================================================
//
// взвешенный ритм для каждой ноты
//
// ====================================================

(
~makeMarkovPolyrhythmPattern = { |candidates, transitionMatrix, baseKeepProbs, decays, rhythmMenu|
    Prout({
        var currentIdx = (0..(candidates.size - 1)).choose;
        var repeats = 0;
        var currentBaseKeepProb, currentDecay, keepProb;
        var currentWeights, availableIndices, filteredWeights;
        var currentRhythmMenu, chosenDur;

        loop {
            // 1. Извлекаем ритмическое «меню» для текущей ноты
            currentRhythmMenu = rhythmMenu[currentIdx];

            // 2. Делаем взвешенный выбор длительности из этого меню
            // ИСПРАВЛЕНО: wchoose вызывается у массива значений (\values), веса передаются внутрь
            chosenDur = currentRhythmMenu[\values].wchoose(currentRhythmMenu[\weights].normalizeSum);

            // 3. Отдаем событие во внешний поток
            (
                degree: candidates[currentIdx],
                dur: chosenDur
            ).yield;

            // 4. Расчеты для следующего шага
            currentBaseKeepProb = baseKeepProbs[currentIdx];
            currentDecay = decays[currentIdx];
            keepProb = currentBaseKeepProb * (currentDecay ** repeats);

            if (keepProb.coin) {
                // Нота удерживается, увеличиваем счетчик
                repeats = repeats + 1;
            } {
                // Переходим на новую ноту по марковской матрице
                currentWeights = transitionMatrix[currentIdx];
                availableIndices = (0..(candidates.size - 1)).reject({ |idx| idx == currentIdx });
                filteredWeights = currentWeights[availableIndices];

                if (filteredWeights.sum == 0) {
                    filteredWeights = Array.fill(filteredWeights.size, { 1 });
                };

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

// Двумерная структура меню ритмов (Словари со скобками () в SuperCollider по умолчанию создают Events)
~rhythmMenu = [
    (values: [0.4, 0.8, 0.2], weights: [0.5, 0.4, 0.1]),  // Нота 0
    (values: [0.2, 0.1, 0.4], weights: [0.6, 0.3, 0.1]),  // Нота 2
    (values: [0.2, 0.1],      weights: [0.5, 0.5]),       // Нота 4
    (values: [0.4, 0.8, 0.1], weights: [0.4, 0.5, 0.1]),  // Нота 7
    (values: [0.1, 0.05],     weights: [0.8, 0.2])        // Нота 9
];

// --- Запуск ---
Pchain(
    Pbind(
        \scale, Scale.minor,
        \amp, 0.2,
        \legato, 0.8 // Управляет артикуляцией (длительностью звучания синта внутри \dur)
    ),
    ~makeMarkovPolyrhythmPattern.(~candidates, ~matrix, ~probs, ~decays, ~rhythmMenu)
).play;
)


// ====================================================
//
// управление громкостью
//
// ====================================================

(
~makeMarkovExpressivePattern = { |candidates, transitionMatrix, baseKeepProbs, decays, rhythmMenu, ampDecay = 0.85, baseLegato = 0.9, legatoDecay = 0.75, minDur = 0.05, maxDur = 0.8|
    Prout({
        var currentIdx = (0..(candidates.size - 1)).choose;
        var repeats = 0;
        var currentBaseKeepProb, currentDecay, keepProb;
        var currentWeights, availableIndices, filteredWeights;
        var currentRhythmMenu, chosenDur;
        var baseAmp, dynamicAmp, dynamicLegato;

        loop {
            currentRhythmMenu = rhythmMenu[currentIdx];
            chosenDur = currentRhythmMenu[\values].wchoose(currentRhythmMenu[\weights].normalizeSum);

            // 1. ЗАВИСИМОСТЬ ГРОМКОСТИ ОТ ДЛИТЕЛЬНОСТИ
            // Масштабируем длительность от minDur..maxDur в диапазон громкости 0.08..0.35
            // Долгие ноты (0.8) получат базовый amp в районе 0.35, а короткие (0.05) — около 0.08
            baseAmp = chosenDur.linlin(minDur, maxDur, 0.08, 0.35);

            // 2. УЧЕТ ПОВТОРОВ И ЖИВАЯ РАНДОМИЗАЦИЯ (ВЕЛОСИТИ)
            // Умножаем на затухание от повторов и добавляем небольшое случайное отклонение (+/- 0.02)
            dynamicAmp = (baseAmp * (ampDecay ** repeats)) + rrand(-0.02, 0.02);
            // Ограничиваем amp, чтобы случайное отклонение не вывело его за безопасные рамки [0.01, 0.4]
            dynamicAmp = dynamicAmp.clip(0.01, 0.4);

            // 3. Артикуляция с учетом повторов
            dynamicLegato = baseLegato * (legatoDecay ** repeats);

            // Отдаем событие
            (
                degree: candidates[currentIdx],
                dur: chosenDur,
                amp: dynamicAmp,
                legato: dynamicLegato
            ).yield;

            // Расчеты для следующего шага
            currentBaseKeepProb = baseKeepProbs[currentIdx];
            currentDecay = decays[currentIdx];
            keepProb = currentBaseKeepProb * (currentDecay ** repeats);

            if (keepProb.coin) {
                repeats = repeats + 1;
            } {
                currentWeights = transitionMatrix[currentIdx];
                availableIndices = (0..(candidates.size - 1)).reject({ |idx| idx == currentIdx });
                filteredWeights = currentWeights[availableIndices];

                if (filteredWeights.sum == 0) {
                    filteredWeights = Array.fill(filteredWeights.size, { 1 });
                };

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

~rhythmMenu = [
    (values: [0.4, 0.8, 0.2], weights: [0.5, 0.4, 0.1]),
    (values: [0.2, 0.1, 0.4], weights: [0.6, 0.3, 0.1]),
    (values: [0.2, 0.1],      weights: [0.5, 0.5]),
    (values: [0.4, 0.8, 0.1], weights: [0.4, 0.5, 0.1]),
    (values: [0.1, 0.05],     weights: [0.8, 0.2])
];

// --- Запуск ---
Pchain(
    Pbind(\scale, Scale.minor),
    ~makeMarkovExpressivePattern.(
        ~candidates,
        ~matrix,
        ~probs,
        ~decays,
        ~rhythmMenu,
        ampDecay: 0.85,     // Затухание при повторах
        baseLegato: 0.9,    // Начальное легато
        legatoDecay: 0.8,   // Становление стаккато при повторах
        minDur: 0.05,       // Минимальная длительность из меню (для масштабирования)
        maxDur: 0.8         // Максимальная длительность из меню (для масштабирования)
    )
).play;
)


////////////////////////////////////
зависимость \dur от количества повторов repeats

(
~makeMarkovCinematicPattern = { |
    candidates, transitionMatrix, baseKeepProbs, decays, rhythmMenu,
    ampDecay = 0.85, baseLegato = 0.9, legatoDecay = 0.75,
    durDecay = 0.75, // Коэффициент рикошета: < 1 ускоряет повторы (дробь), > 1 замедляет
    minDur = 0.05, maxDur = 0.8
|
    Prout({
        var currentIdx = (0..(candidates.size - 1)).choose;
        var repeats = 0;
        var currentBaseKeepProb, currentDecay, keepProb;
        var currentWeights, availableIndices, filteredWeights;
        var currentRhythmMenu, baseDur, chosenDur;
        var baseAmp, dynamicAmp, dynamicLegato, dynamicPan;

        loop {
            currentRhythmMenu = rhythmMenu[currentIdx];

            // 1. ДИНАМИЧЕСКИЙ РИТМ (РИКОШЕТ)
            // Выбираем базовую длительность из меню
            baseDur = currentRhythmMenu[\values].wchoose(currentRhythmMenu[\weights].normalizeSum);
            // При повторах масштабируем длительность (например, ускоряем с каждым шагом)
            chosenDur = baseDur * (durDecay ** repeats);
            // Ограничиваем снизу, чтобы ноты не слились в бесконечный ультразвуковой гул
            chosenDur = chosenDur.clip(0.03, 2.0);

            // 2. ВЕСОМОСТЬ ГРОМКОСТИ И ЖИВАЯ РАНДОМИЗАЦИЯ
            // Базовый amp зависит от базовой длительности (длинные — громче)
            baseAmp = baseDur.linlin(minDur, maxDur, 0.08, 0.35);
            // Применяем затухание от повторов и живой «вдох» исполнителя
            dynamicAmp = (baseAmp * (ampDecay ** repeats)) + rrand(-0.02, 0.02);
            dynamicAmp = dynamicAmp.clip(0.01, 0.4);

            // 3. АРТИКУЛЯЦИЯ СУСТЕЙНА
            dynamicLegato = baseLegato * (legatoDecay ** repeats);

            // 4. ПРОСТРАНСТВЕННОЕ РАСПРЕДЕЛЕНИЕ (PAN)
            // Если это первый удар (repeats == 0), то панорама близко к центру.
            // С ростом повторов нота начинает "разлетаться" по сторонам:
            // Знак (1 или -1) меняется каждый шаг на основе четности повторов, а амплитуда панорамы растет
            if (repeats == 0) {
                dynamicPan = rrand(-0.1, 0.1); // Почти по центру
            } {
                // Раскачиваем стереобазу до максимальных значений +/- 0.8
                var panSpread = (0.1 + (0.15 * repeats)).clip(0.0, 0.8);
                var direction = if(repeats.odd, 1, -1);
                dynamicPan = direction * panSpread;
            };

            // Отдаем упакованное событие
            (
                degree: candidates[currentIdx],
                dur: chosenDur,
                amp: dynamicAmp,
                legato: dynamicLegato,
                pan: dynamicPan
            ).yield;

            // Расчеты для следующего шага
            currentBaseKeepProb = baseKeepProbs[currentIdx];
            currentDecay = decays[currentIdx];
            keepProb = currentBaseKeepProb * (currentDecay ** repeats);

            if (keepProb.coin) {
                repeats = repeats + 1;
            } {
                currentWeights = transitionMatrix[currentIdx];
                availableIndices = (0..(candidates.size - 1)).reject({ |idx| idx == currentIdx });
                filteredWeights = currentWeights[availableIndices];

                if (filteredWeights.sum == 0) {
                    filteredWeights = Array.fill(filteredWeights.size, { 1 });
                };

                currentIdx = availableIndices.wchoose(filteredWeights.normalizeSum);
                repeats = 0; // Сброс: новая нота вернется в центр стереобазы и наберет полную громкость
            };
        }
    });
};
)

(
// --- Данные ---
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

~rhythmMenu = [
    (values: [0.4, 0.8, 0.2], weights: [0.5, 0.4, 0.1]),
    (values: [0.2, 0.1, 0.4], weights: [0.6, 0.3, 0.1]),
    (values: [0.2, 0.1],      weights: [0.5, 0.5]),
    (values: [0.4, 0.8, 0.1], weights: [0.4, 0.5, 0.1]),
    (values: [0.1, 0.05],     weights: [0.8, 0.2])
];

// --- Запуск ---
Pchain(
    Pbind(\scale, Scale.minor),
    ~makeMarkovCinematicPattern.(
        ~candidates,
        ~matrix,
        ~probs,
        ~decays,
        ~rhythmMenu,
        ampDecay: 0.82,     // Чуть быстрее затихает при дроби
        baseLegato: 0.95,
        legatoDecay: 0.75,  // Быстро уходит в стаккато при ускорении
        durDecay: 0.72,     // Эффект "рикошета": каждый повтор на ~28% быстрее предыдущего
        minDur: 0.05,
        maxDur: 0.8
    )
).play;
)
