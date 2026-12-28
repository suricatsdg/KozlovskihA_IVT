uses
  crt;

function f(x: real): real;
begin
  f := 2.0 * x * x * x - 2.0 * x * x - x + 16.0;
end;

function F_exact(x: real): real;
begin
  F_exact := (x * x * x * x / 2.0) - (2.0 * x * x * x / 3.0) - (x * x / 2.0) + 16.0 * x;
end;

function trapezoid_method(a, b, h: real): real;
var
  i, n: integer;
  sum, x: real;
begin
  n := Round((b - a) / h);
  if n < 1 then n := 1;
  h := (b - a) / n;
  sum := (f(a) + f(b)) / 2.0;
  for i := 1 to n - 1 do
  begin
    x := a + i * h;
    sum := sum + f(x);
  end;
  trapezoid_method := sum * h;
end;

procedure DrawMenu;
var
  i: integer;
  items: array[1..7] of String;
begin
  items[1] := '1. Ввод пределов интегрирования (a, b)';
  items[2] := '2. Ввод шага интегрирования (h)';
  items[3] := '3. Информация о функции и корне';
  items[4] := '4. Численный расчёт (Метод трапеций)';
  items[5] := '5. Расчёт точного значения (Ньютон-Лейбниц)';
  items[6] := '6. Оценка абсолютной и относительной погрешности';
  items[7] := '7. Выход';

  ClrScr;
  for i := 1 to 7 do
  begin
    GotoXY(1, i);
    write('   ', items[i]);
  end;
end;

procedure DrawArrow(i: integer; on: boolean);
begin
  GotoXY(1, i);
  if on then
    write(' > ')
  else
    write('   ');
end;

var
  a, b: real;
  h: real;
  num_result, exact_result, root_val: real;
  selected, oldSelected: integer;
  exitProgram: boolean;
  limitsSet: boolean;
  stepSet: boolean;
  ch: char;
  s: string;
  code: integer;
begin
  a := -1; b := 0; h := 1;
  num_result := 0;
  exact_result := 0;
  selected := 1;
  exitProgram := false;
  limitsSet := false;
  stepSet := false;
  root_val := -1.78649;

  DrawMenu;
  DrawArrow(selected, true);

  while not exitProgram do
  begin
    ch := ReadKey;
    if ch = #0 then
    begin
      ch := ReadKey;
      if (ch = #72) or (ch = #80) then
      begin
        oldSelected := selected;
        if ch = #72 then
        begin
          selected := selected - 1;
          if selected < 1 then selected := 7;
        end
        else
        begin
          selected := selected + 1;
          if selected > 7 then selected := 1;
        end;
        DrawArrow(oldSelected, false);
        DrawArrow(selected, true);
      end;
    end
    else if (ch = #13) or (ch = ' ') then
    begin
      ClrScr;
      case selected of
        1:
        begin
          writeln('Ввод пределов интегрирования');
          writeln('Левый предел a должен быть не меньше ', root_val:0:5);
          repeat
            write('Введите нижний предел a: ');
            ReadLn(s);
            Val(s, a, code);
            if (code <> 0) or (s = '') then
            begin
              writeln('Ошибка: введено не число (дроби через точку)!');
              a := root_val - 1;
            end
            else if a < root_val then
              writeln('Ошибка: a должно быть не меньше ', root_val:0:5);
          until a >= root_val;
          repeat
            write('Введите верхний предел b: ');
            ReadLn(s);
            Val(s, b, code);
            if (code <> 0) or (s = '') then
            begin
              writeln('Ошибка: введено не число (дроби через точку)!');
              b := a;
            end
            else if b <= a then
              writeln('Ошибка: Верхний предел b должен быть больше a!');
          until b > a;
          num_result := 0;
          exact_result := 0;
          limitsSet := true;
          writeln('Успешно! Пределы: [', a:0:2, '; ', b:0:2, ']');
        end;

        2:
        begin
          writeln('Ввод шага интегрирования');
          repeat
            write('Введите шаг h (h >= 1e-6; h > 0): ');
            ReadLn(s);
            Val(s, h, code);

            if (code <> 0) or (s = '') then
            begin
              writeln('Ошибка: введено не число (дроби через точку)!');
              h := 0;
            end
            else if h <= 0 then
              writeln('Ошибка: Шаг должен быть больше нуля!')
            else if h < 1e-6 then
              writeln('Ошибка: шаг должен быть не меньше 1e-6!');
          until h >= 1e-6;

          stepSet := true;
          writeln('Успешно! Шаг: ', h:0:5);
        end;

        3:
        begin
          writeln('--- Информация о функции ---');
          writeln('Кривая: y = 2*x^3 - 2*x^2 - x + 16');
          writeln('Единственный вещественный корень: x0 = ', root_val:0:5);
          writeln('Правее корня кривая лежит над осью OX, левее - под ней.');
          writeln('Площадь считается от a до b, при этом a >= x0.');
          if limitsSet then
            writeln('Текущие пределы: [', a:0:2, '; ', b:0:2, ']')
          else
            writeln('Пределы ещё не введены.');
          if stepSet then
            writeln('Текущий шаг: ', h:0:5)
          else
            writeln('Шаг ещё не введён.');
        end;

        4:
        begin
          writeln('Численный расчёт');
          if (not limitsSet) or (not stepSet) then
            writeln('Ошибка: Сначала введите пределы (п.1) и шаг (п.2)!')
          else
          begin
            num_result := trapezoid_method(a, b, h);
            writeln('Результат (метод трапеций): ', num_result:0:4);
          end;
        end;

        5:
        begin
          writeln('Точный расчёт');
          if not limitsSet then
            writeln('Ошибка: Сначала введите пределы интегрирования (п.1)!')
          else
          begin
            exact_result := F_exact(b) - F_exact(a);
            writeln('Точное значение: ', exact_result:0:4);
          end;
        end;

        6:
        begin
          writeln('--- Оценка погрешности ---');
          if (not limitsSet) or (exact_result = 0) or (num_result = 0) then
            writeln('Ошибка: Выполните расчеты (п.4 и п.5)!')
          else
          begin
            writeln('Абсолютная погрешность: ', abs(exact_result - num_result):0:4);
            writeln('Относительная погрешность: ',
              (abs(exact_result - num_result) / abs(exact_result)) * 100 : 0 : 4, ' %');
          end;
        end;

        7:
        begin
          writeln('Выход из программы.');
          exitProgram := true;
        end;
      end;

      if not exitProgram then
      begin
        writeln('Для возврата в меню нажмите любую клавишу...');
        ReadKey;
        DrawMenu;
        DrawArrow(selected, true);
      end;
    end;
  end;
end.