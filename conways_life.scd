(
// 1. Функция для генерации следующего поколения
~nextGeneration = { |grid|
    var numRows = grid.size;
    var numCols = grid[0].size;
    // Создаем новый массив, заполненный нулями
    var nextGrid = Array.fill(numRows, { Array.fill(numCols, 0) });

    numRows.do { |r|
        numCols.do { |c|
            var liveNeighbors = 0;
            var currentState = grid[r][c];

            // Считаем живых соседей в циклическом пространстве (тор)
            (-1..1).do { |i|
                (-1..1).do { |j|
                    if ((i == 0) and: { j == 0 }) {
                        // Пропускаем саму клетку
                    } {
                        var neighborRow = (r + i) % numRows;
                        var neighborCol = (c + j) % numCols;
                        liveNeighbors = liveNeighbors + grid[neighborRow][neighborCol];
                    };
                };
            };

            // Применяем правила Конвея
            if (currentState == 1) {
                // Клетка жива: умирает от одиночества или перенаселения
                if ((liveNeighbors == 2) or: { liveNeighbors == 3 }) {
                    nextGrid[r][c] = 1;
                } {
                    nextGrid[r][c] = 0;
                };
            } {
                // Клетка мертва: оживает, если соседей ровно 3
                if (liveNeighbors == 3) {
                    nextGrid[r][c] = 1;
                } {
                    nextGrid[r][c] = 0;
                };
            };
        };
    };

    nextGrid; // Возвращаем новое состояние поля
};

// 2. Функция визуализации поля в Post Window
~printGrid = { |grid|
    var output = "";
    grid.do { |row|
        row.do { |cell|
            // Используем '■ ' для живой клетки и '. ' для мертвой
            output = output ++ if(cell == 1, { "■ " }, { ". " });
        };
        output = output ++ "\n";
    };
    output.postln;
};

// 3. НОВАЯ ФУНКЦИЯ: Случайное заполнение поля
// density — вероятность появления живой клетки (например, 0.25 = 25% поля будет заполнено)
~randomGrid = { |rows, cols, density = 0.25|
    Array.fill(rows, {
        Array.fill(cols, {
            if(density.coin, { 1 }, { 0 });
        });
    });
};
)

(
fork {
    // Создаем начальное поле 10x10
    var width = 10, height = 10;
    var myGrid = Array.fill(height, { Array.fill(width, 0) });

    // Инициализируем фигуру "Глайдер" (Glider)
    myGrid[1][2] = 1;
    myGrid[2][3] = 1;
    myGrid[3][1] = 1;
    myGrid[3][2] = 1;
    myGrid[3][3] = 1;

    "--- Начальное состояние ---".postln;
    ~printGrid.(myGrid);

    // Запускаем цикл на 12 поколений с паузой в 0.2 секунды
    12.do { |i|
        0.2.wait;
        myGrid = ~nextGeneration.(myGrid);
        ("--- Поколение " ++ (i + 1) ++ " ---").postln;
        ~printGrid.(myGrid);
    };
}
)


// Пример запуска со случайным полем:
(
fork {
    // Создаем случайное поле 15x15 с плотностью 20%
    var myGrid = ~randomGrid.(15, 15, 0.2);

    "--- Стартовый хаос ---".postln;
    ~printGrid.(myGrid);

    10.do { |i|
        0.3.wait;
        myGrid = ~nextGeneration.(myGrid);
        ("--- Поколение " ++ (i + 1) ++ " ---").postln;
        ~printGrid.(myGrid);
    };
}
)

=========================================
сонификация



(
// =====================================================================
// 2. СИНТЕЗАТОР: Мягкий FM-синтез для прозрачного полифонического звука
// =====================================================================
SynthDef(\fmCell, { |out = 0, freq = 440, amp = 0.1, pan = 0.0, release = 0.4|
    var mod, car, env;

    // Мягкая огибающая громкости с быстрым спадом (percussive)
    env = EnvGen.ar(Env.perc(0.005, release), doneAction: 2);

    // Модулятор: частота привязана к несущей (гармоническое соотношение 2:1)
    // Малый индекс модуляции (pmIndex) дает минимум чистых обертонов
    mod = SinOsc.ar(freq * 2) * freq * Line.kr(0.8, 0.1, release);

    // Несущая (Carrier)
    car = SinOsc.ar(freq + mod);

    // Вывод звука с панорамированием и огибающей
    Out.ar(out, Pan2.ar(car * env * amp, pan));
}).add;
)


// =====================================================================
// 4. ЗАПУСК ИГРЫ И СОНИФИКАЦИИ
// =====================================================================
(
fork {
    // Параметры поля (для музыки хорошо подходит 12-16 строк)
    var numRows = 12;
    var numCols = 16;
    var myGrid = ~randomGrid.(numRows, numCols, 0.22); // 22% заполнения

    // Музыкальный лад: Пентатоника Минор (в ней любые ноты звучат консонансно)
    // Индексы строк (снизу вверх) будут проецироваться на эти MIDI-ноты
    // var scale = Scale.minorPentatonic; // C-Minor Pentatonic
	// var scale = Scale.minorPentatonic.degrees + 48;

	var scale = Scale.dorian.degrees + 48;

	// Scale.directory;

    // Темп: длительность одного шага по оси X (в секундах)
    var stepDuration = 0.15;

    "--- Начало эволюции и сонификации ---".postln;
    ~printGrid.(myGrid);

    // Бесконечный цикл симуляции
    inf.do { |generation|

        // Сканируем поле по столбцам (слева направо)
        numCols.do { |c|

            // Вычисляем панораму в зависимости от текущего столбца X
            // (левые столбцы звучат слева, правые — справа)
            var currentPan = (c / (numCols - 1)) * 2 - 1;

            numRows.do { |r|
                // Если клетка жива
                if (myGrid[r][c] == 1) {
                    // Инвертируем R, чтобы нижняя строка (высокий индекс) была басом,
                    // а верхняя строка (индекс 0) — высокими нотами
                    var noteIndex = (numRows - 1) - r;
					// var midiNote = scale[noteIndex % scale.size];
					// уйдет в более высокие октавы для самых верхних строк
                    var midiNote = scale[noteIndex % scale.size] + ((noteIndex / scale.size).asInteger * 12);


					// midiNote.postln;

                    // Запускаем синтезатор
                    Synth(\fmCell, [
                        \freq, midiNote.midicps,
                        \amp, 0.05, // небольшая громкость, чтобы аккорды не перегружали мастер
                        \pan, currentPan,
                        \release, 0.5
                    ]);
                };
            };

			stepDuration = rrand(1, 8) * 0.15;

            // Ждем перед переходом к следующему столбцу
            stepDuration.wait;
        };

        // Как только дошли до конца поля справа:
        // 1. Рассчитываем следующее поколение
        myGrid = ~nextGeneration.(myGrid);

        // 2. Печатаем в Post Window
        ("--- Поколение " ++ (generation + 1) ++ " ---").postln;
        ~printGrid.(myGrid);
    };
}
)