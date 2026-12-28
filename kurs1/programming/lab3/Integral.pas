uses
  crt;
function f(x: real): real;
begin
  f := x * x * x - x * x - x + 12.0;
end;
function F_exact(x: real): real;
begin
  F_exact := (x * x * x * x / 4.0) - (x * x * x / 3.0) - (x * x / 2.0) + 12.0 * x;
end;
function trapezoid_method(a, b: real; h: integer): real;
var
  i: integer;
  sum, x, n: real;
begin
  n := (b - a) / h;                 

  sum := (f(a) + f(b)) / 2.0;
  for i := 1 to h - 1 do
  begin
    x := a + i * n;
    sum := sum + f(x);
  end;
  trapezoid_method := sum * n;         
end;
procedure DrawMenu;
var
  i: integer;
  items: array[1..6] of String;
begin
  items[1] := '1. Ввод пределов интегрирования (a, b)';
  items[2] := '2. Ввод количества шагов интегрирования (h)';
  items[3] := '3. Численный расчёт (метод трапеций)';
  items[4] := '4. Расчёт точного значения (Ньютон-Лейбниц)';
  items[5] := '5. Оценка абсолютной и относительной погрешности';
  items[6] := '6. Выход';
  ClrScr;
  for i := 1 to 6 do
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
  h: integer;
  num_result, exact_result, root_val: real;
  selected, oldSelected: integer;
  exitProgram: boolean;
  ch: char;
  s: string;
  code: integer;
begin
  a := -3; b := 0; h := 0;
  num_result := 0;
  exact_result := 0;
  selected := 1;
  exitProgram := false;
  root_val := -2.1258;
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
          if selected < 1 then selected := 6;
        end
        else
        begin
          selected := selected + 1;
          if selected > 6 then selected := 1;
        end;
        DrawArrow(oldSelected, false);
        DrawArrow(selected, true);
      end;
    end
    else if ch = #13 then
    begin
      ClrScr;
      if selected = 1 then
      begin
        writeln('Ввод пределов интегрирования');
        writeln('Левый предел a должен быть больше ', root_val:0:4);
        repeat
          write('Введите нижний предел a: ');
          ReadLn(s);
          Val(s, a, code);
          if (code <> 0) or (s = '') then
          begin
            writeln('Ошибка: введено не число!');
            a := root_val - 1;
          end
          else if a < root_val then
            writeln('Ошибка: a должно быть больше ', root_val:0:4);
        until a >= root_val;
        repeat
          write('Введите верхний предел b: ');
          ReadLn(s);
          Val(s, b, code);
          if (code <> 0) or (s = '') then
          begin
            writeln('Ошибка: введено не число!');
            b := a;
          end
          else if b <= a then
            writeln('Ошибка: Верхний предел b должен быть больше a!');
        until b > a;
        num_result := 0;
        exact_result := 0;
        writeln('Успешно! Пределы: [', a:0:2, '; ', b:0:2, ']');
      end
      else if selected = 2 then
      begin
        writeln('Ввод количество шагов интегрирования');
        repeat
          write('Введите число отрезков (h > 0), h - натуральное число: ');
    ReadLn(s);
    Val(s, h, code);
    if (code <> 0) or (s = '') then
    begin
      writeln('Ошибка!');
      h := 0;
    end
    else if h <= 0 then
      writeln('Ошибка: число отрезков должно быть больше нуля!');
  until h > 0;
  writeln('Успешно! Число отрезков: ', h);
      end
      else if selected = 3 then
      begin
        writeln('Численный расчёт');
        if (h=0) then
          writeln('Ошибка: Сначала введите пределы (п.1) и шаг (п.2)!')
        else
        begin
          num_result := trapezoid_method(a, b, h);
          writeln('Результат (метод трапеций): ', num_result:0:4);
        end;
      end
      else if selected = 4 then
      begin
        writeln('Точный расчёт');
        if b<a then
          writeln('Ошибка: Сначала введите пределы интегрирования (п.1)!')
        else
        begin
          exact_result := F_exact(b) - F_exact(a);
          writeln('Точное значение: ', exact_result:0:4);
        end;
      end
      else if selected = 5 then
      begin
        ClrScr;
        writeln('Оценка погрешности');
        if (exact_result = 0) or (num_result = 0) then
          writeln('Ошибка: Выполните расчеты (п.3 и п.4)!')
        else
        begin
          writeln('Абсолютная погрешность: ', abs(exact_result - num_result):0:4);
          writeln('Относительная погрешность: ',
            (abs(exact_result - num_result) / abs(exact_result)) * 100 : 0 : 4, ' %');
        end;
      end
      else if selected = 6 then
      begin
        writeln('Выход из программы.');
        exitProgram := true;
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
