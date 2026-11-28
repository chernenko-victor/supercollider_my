NetAddr.langPort;
// see IP address of computer where Supercollider runs
// in network settings or in terminal with 'ifconfig' command
// input port and IP to OSC sender soft

// see all incoming OSC messages
OSCFunc.trace(true); // Turn posting on
OSCFunc.trace(false); // Turn posting off

// control synth parameter with OSC
(
SynthDef(\sin_proto, {
	arg freq = 440;
	var sig = SinOsc.ar(freq);
	Out.ar(0, sig * 0.2);
}).add;
)

~sin = Synth(\sin_proto);
~sin.set(\freq, 220);
~sin.free;

(
o = OSCFunc(
	{
		arg ...args; // all input argument to array 'args'
		args.postln;
		// args[0][1] is osc value
		(args[0][1] * 1000).postln; //[/fader1, 0.29648995399475]
		~sin.set(\freq, args[0][1] * 1000);
    },
	'/fader1' // osc path
);
)

/*
что получает функция
[
	[
      /fader1, // path
      0.17179131507874 // value
    ],
	9503.446287, // time
	a NetAddr(127.0.0.1, 65535), // sender
	57120 // receive port
]
*/

o.free;

(
// Имитируем отправку на локальный порт SuperCollider (57120)
var local = NetAddr("127.0.0.1", 57120);

// Отправляем адрес и 4 разнородных аргумента
local.sendMsg("/pad/settings", "MainButton", 255, 0.85, true);
)

(
~pad_settings__listener = OSCFunc(
	{
		arg ...args; // all input argument to array 'args'
		args.postln;
		// args[0][1, args[0][2], ... is values
    },
	'/pad/settings' // osc path
);
)

/*
Определение типов

В SuperCollider каждый объект знает свой класс. Вы можете использовать метод .class, чтобы узнать точный тип пришедшего аргумента, или методы проверки вроде .isString, .isInteger, .isFloat.

Пример
(
OSCdef(\typeDetector, { |msg|
    "--- Анализ типов аргументов ---".postln;

    // Пробегаем циклом по всем аргументам, пропуская msg[0] (так как это сам OSC-адрес)
    msg[1..].do({ |argVal, index|
        var realIndex = index + 1;

        // 1. Выводим точный класс переменной (.class)
        ("Аргумент №" + realIndex + ":" + argVal + " имеет тип ->" + argVal.class).postln;

        // 2. Пример проверки типа через логические методы:
        if (argVal.isString)  { "   -> Это строка, её можно вывести на экран.".postln };
        if (argVal.isInteger) { "   -> Это целое число, отлично подойдет для MIDI-ноты или ID.".postln };
        if (argVal.isFloat)   { "   -> Это дробь, идеальна для громкости или частоты.".postln };

        // Булевы типы (True / False) проверяются прямым сравнением с классами True / False
        if (argVal.class == True or: { argVal.class == False }) {
            "   -> Это логический переключатель (вкл/выкл).".postln
        };

        "".postln;
    });
}, '/test/types');
)

*/

//////////////////////////////////////////////
// ~remote_port = 65535
// ~remote_ip = 1.2.3.4

~remote_port = 57121
~remote_ip = "127.0.0.1"


// send message to remote
b = NetAddr.new(~remote_ip, ~remote_port);    // create the NetAddr
b.sendMsg("/fader1", 0.8);
b.free;