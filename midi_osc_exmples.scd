// midi out : hse/lsn2.scd
// midi in : hse/lsn7.scd

// osc receive, send : osc_new.scd

============================================================
// osc_send.scd

// 1. pattern send (\type, \osc)

// 2. osc send from super collider server
SendReply.kr(sendTrigger, '/to_client_multi', [ampSignal, freqSignal]);

// 3. only when signal changes
var changeTrigger = Changed.kr(dataSignal);


// 4. Onset Detector
Amplitude -> var peakDetected = amp > threshold; -> Trig1.kr(peakDetected, duration: 0.15);
============================================================


// osc_pbind_gui.scd

OSCdef(\globalAmpListener, { |msg|
    // msg[0] будет содержать точный адрес, с которого пришел сигнал (например, '/synth5/amp')
    var exactAddress = msg[0];
    var ampValue = msg[3];

    defer {
        "Пришел сигнал от %. Громкость: %".format(exactAddress, ampValue).postln;
    };
}, '/synth*/amp'); // Поймает /synth1/amp, /synth2/amp, /synth9/amp и т.д.


Когда defer ОБЯЗАТЕЛЕН (AppClock)Это всё, что связано с визуальной частью программы и её интерфейсом:Любое управление GUI: Изменение цвета кнопок, движение ползунков (~slider.value_), обновление текста.Открытие новых окон: Создание Window.new или графических панелей .gui.Тяжелые дисковые операции: Попытка открыть диалоговое окно выбора файла.

Если ваш Task или Pdef были запущены на AppClock (например, задача, которая раз в секунду обновляет текст на экране) — defer ОБЯЗАТЕЛЕН.