# Таймер зворотного відліку на Verilog

Українська · [English](README.en.md)

4-бітний таймер приймає значення від 0 до 15 і після заданої кількості періодів тактового сигналу видає однотактний імпульс `done`. Проєкт демонструє синхронний лічильник, скінченний автомат і самоперевірний тестбенч.

## Запуск симуляції

Потрібен Icarus Verilog. У VS Code відкрийте папку `countdown_timer`, виберіть **Terminal → New Terminal** і виконайте з кореня проєкту в PowerShell:

```powershell
New-Item -ItemType Directory -Force build
iverilog -g2012 -s countdown_timer_tb -o build/timer.vvp rtl/countdown_timer.v tb/countdown_timer_tb.sv
vvp build/timer.vvp
```

Якщо PowerShell не знаходить `iverilog`, а MSYS2 встановлено в `C:\msys64`, додайте шлях до програм у поточному терміналі:

```powershell
$env:Path = 'C:\msys64\ucrt64\bin;' + $env:Path
```

## Структура

| Файл | Призначення |
|---|---|
| [rtl/countdown_timer.v](rtl/countdown_timer.v) | RTL на Verilog: регістр відліку й автомат станів. |
| [tb/countdown_timer_tb.sv](tb/countdown_timer_tb.sv) | Самоперевірний тестбенч на SystemVerilog. |
| [README.en.md](README.en.md) | Англомовна документація. |

## Робота таймера

Таймер приймає `start` на фронті наростання `clk` у стані `IDLE` і зберігає `ticks`. Для додатного значення він переходить у `COUNT` (`busy=1`). Коли відлік досягає нуля, таймер переходить у `DONE` (`done=1`) на один такт. Якщо `ticks=0`, перехід у `DONE` відбувається на фронті запуску. Запити `start` у станах `COUNT` і `DONE` ігноруються. Синхронний `reset` має пріоритет над `start` і повертає таймер в `IDLE`.

| Фронт для `ticks=3` | `remaining` | `busy` | `done` |
|---|---:|---:|---:|
| 0 (запуск) | 3 | 1 | 0 |
| 1 | 2 | 1 | 0 |
| 2 | 1 | 1 | 0 |
| 3 | 0 | 0 | 1 |
| 4 | 0 | 0 | 0 |

## Перевірка

Симуляція пройшла в Icarus Verilog 13.0. Тестбенч перевіряє `busy` і `done` для всіх 16 значень `ticks`, синхронний скид, повторний запуск та ігнорування `start` у станах `COUNT` і `DONE`. Після успішного проходження виводиться:

```text
PASS: all 16 countdown values, reset, restart, and overlapping start
```

Файл `build/timer.vcd` можна відкрити у GTKWave. Перший відлік після скиду відповідає таблиці. Для перегляду додайте `clk`, `reset`, `start`, `ticks`, `busy`, `done` і внутрішній сигнал `dut.remaining`. Проєкт перевірено в RTL-симуляції.
