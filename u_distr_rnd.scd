(
// Настройки диапазона для примера
~low = 10.0;
~high = 50.0;


// 3. U-квадратичное распределение (Парабола)
~uQuadratic = { |low, high|
    var u = 1.0.rand;
    // .cbrt — кубический корень (выполняется корректно для отрицательных чисел)
	var root = (((4 * u - 2).cbrt) * 0.39685) + 0.5;
    low + ((high - low) * root);
};

// 3.2 U-квадратичное распределение (Парабола) + управляемая середина
~uQuadraticMiddleCtrl = {
	arg low = 0.0, high = 1.0, middle_depth = 0;
    var u = 1.0.rand, middle = 1.0.rand * middle_depth;
    // .cbrt — кубический корень (выполняется корректно для отрицательных чисел)
	var root = (((4 * u - 2).cbrt) * 0.39685) + 0.5;
	root = root + middle;
    low + ((high - low) * root);
};


// просто собрал функцию где быстрых и медленных много, а середины мало

~three_regions = {
	arg regions_weigth = [10, 3, 8];
	// var rand = [1,2,3].wchoose([8, 3, 20].normalizeSum);
	var rand = [1,2,3].wchoose(regions_weigth.normalizeSum);
	case
	{rand == 1} {(1..10).choose / 50}
	{rand == 2} {(1..10).choose / 10}
	{(3..12).choose * 1.5};
};
)

=============================== ===============
как сделать большой конраст в значениях
на краях диапазона часто, а в центре редко

=============================================

/*
не подходит
{10 - 10.bilinrand}.dup(1000).histo.plot;

[{20-(10.gauss(0.01))}.dup(1000).histo, {10.gauss(10)}.dup(1000).histo, ].plot;

{sin(pi * rrand(0.0, 1.0) / 2) ** 2}.dup(1000).histo.plot;
{sin(pi * rrand(0.0, 1.0) / 2)}.dup(1000).histo.plot;
*/

/*
=====================================================
                   так лучше
==================================================== =


(
// 1. Арксинус (Самый гладкий U-колокол)
~invertedBellArcsine = { |low, high|
    var u = 1.0.rand; // Равномерное [0, 1)
    var standardArcsine = sin(pi * u / 2).squared;
    low + ((high - low) * standardArcsine);
};
)

(
// 2. Двухмодальное Гауссово распределение (Склеенный колокол)
// Используем встроенный метод .gauss(mean, dev)
~bimodalGaussian = { |low, high, stdDev=0.15|
    var scale = high - low;
    var dev = scale * stdDev;
    var result;

    // Бросаем монетку (0 или 1), чтобы выбрать к какому краю прижаться
    if(0.5.coin) {
        result = gauss(low, dev);  // Левый пик
    } {
        result = gauss(high, dev); // Правый пик
    };
    result.clip(low, high); // Обрезаем хвосты по границам
};
)
*/



/*
// Пример теста в консоли (Post Window):
10.do { ~invertedBellArcsine.(~low, ~high).postln };


~invertedBellArcsine_arr = {~invertedBellArcsine.(~low, ~high)}.dup(1000);
~invertedBellArcsine_arr.histo.plot;
~invertedBellArcsine_arr.minItem;
~invertedBellArcsine_arr.maxItem;

~uQuadratic_arr = {~uQuadratic.(~low, ~high)}.dup(1000);
~uQuadratic_arr.histo.plot;
~uQuadratic_arr.minItem;
~uQuadratic_arr.maxItem;


~uQuadraticMiddleCtrl_arr = {~uQuadraticMiddleCtrl.(~low, ~high)}.dup(1000);
~uQuadraticMiddleCtrl_arr.histo.plot("uQuadraticMiddleCtrl middle_depth = 0");
~uQuadraticMiddleCtrl_arr.minItem;
~uQuadraticMiddleCtrl_arr.maxItem;


~uQuadraticMiddleCtrl_some_uniform_arr = {~uQuadraticMiddleCtrl.(~low, ~high, 0.3)}.dup(1000);
~uQuadraticMiddleCtrl_some_uniform_arr.histo.plot("uQuadraticMiddleCtrl middle_depth = 0.3");
~uQuadraticMiddleCtrl_some_uniform_arr.minItem;
~uQuadraticMiddleCtrl_some_uniform_arr.maxItem;
*/

/*
// [1, 2, 3, 4, 6, 8, 12, 16] / 50

~three_regions_arr = {~three_regions.()}.dup(10);
~three_regions_arr = {~three_regions.([10, 2, 5])}.dup(10);

~three_regions_arr = {~three_regions.()}.dup(1000);
~three_regions_arr.histo.plot;
*/