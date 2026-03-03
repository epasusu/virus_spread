% Модель распространения вируса на поле 100x100
% Автор: Е.В. Белоусов, ЮУрГУ
% 100 особей движутся хаотично, одна заражена изначально.
% При контакте здоровые заражаются.
% Анимация, подсчёт итерации полного заражения и остановка.

clear; clc; close all;

%% Параметры модели
L = 100;                % размер поля
N = 100;                % количество особей
step = 2.2 ;               % шаг перемещения 
infect_radius = 2;      % радиус заражения
initial_infected = 1;   % начальное число заражённых

%% Инициализация
% начальные позиции (случайно от 0 до L)
pos = rand(N, 2) * L;

% статусы: 0 – здоров (синий), 1 – заражён (красный)
status = zeros(N, 1);
infected_idx = randi(N);   % случайный индекс первой заражённой особи
status(infected_idx) = 1;

%% Построение графики
figure('Name', 'Модель распространения вируса', 'NumberTitle', 'off');
hold on; grid on;
axis equal;
xlim([0 L]); ylim([0 L]);
title('Модель распространения вируса');
xlabel('X'); ylabel('Y');

% цвета: синий (здоров), красный (заражён)
colors = [0 0 1; 1 0 0];
scat = scatter(pos(:,1), pos(:,2), 30, colors(status+1,:), 'filled');

% текстовая информация на графике
info_str = sprintf('Итерация: 0\nЗаражено: %d / %d', sum(status), N);
text_handle = text(5, 95, info_str, 'FontSize', 12, ...
    'BackgroundColor', 'white', 'EdgeColor', 'black');

% Добавляем копирайт в правый нижний угол
copyright_text = 'Е.В. Белоусов, ЮУрГУ';
text(L-25, 5, copyright_text, 'FontSize', 8, 'Color', [0.5 0.5 0.5], ...
    'BackgroundColor', 'none', 'EdgeColor', 'none');

%% Основной цикл анимации
iter = 0;
full_infection_occurred = false;   % флаг для однократного вывода

% Перед циклом инициализируем параметры GIF
gif_filename = 'virus_spread2.gif';
delay_time = 0.05;      % задержка между кадрами (в секундах)
first_frame = true;

while ~full_infection_occurred
    iter = iter + 1;

    % --- 1. Движение особей (случайное блуждание с шагом step) ---
    displacement = (rand(N, 2) - 0.5) * 2 * step;   % равномерное [-step, step]
    pos = pos + displacement;

    % отражение от границ
    pos(:,1) = reflect(pos(:,1), L);
    pos(:,2) = reflect(pos(:,2), L);

    % --- 2. Заражение ---
    infected = (status == 1);
    healthy = (status == 0);

    if any(infected) && any(healthy)
        pos_inf = pos(infected, :);
        pos_healthy = pos(healthy, :);

        % Векторизованное вычисление минимального расстояния без pdist2
        % (используем implicit expansion, доступен с R2016b)
        num_healthy = size(pos_healthy, 1);
        num_inf = size(pos_inf, 1);

        % reshape pos_inf для расширения: [1, 2, num_inf]
        pos_inf_reshaped = reshape(pos_inf', 1, 2, num_inf);
        % разность координат: [num_healthy, 2, num_inf]
        diff = pos_healthy - pos_inf_reshaped;
        % квадраты расстояний: [num_healthy, 1, num_inf]
        dist2 = sum(diff.^2, 2);
        % минимальный квадрат расстояния по всем заражённым
        min_dist2 = min(dist2, [], 3);
        % минимальное расстояние
        min_dist = sqrt(min_dist2);

        % индексы здоровых особей в общем списке
        healthy_indices = find(healthy);
        % те, кто подошёл ближе радиуса, заражаются
        new_infected = healthy_indices(min_dist < infect_radius);
        status(new_infected) = 1;
    end

    % --- 3. Обновление графика ---
    set(scat, 'XData', pos(:,1), 'YData', pos(:,2), ...
              'CData', colors(status+1,:));
    set(text_handle, 'String', ...
        sprintf('Итерация: %d\nЗаражено: %d / %d', iter, sum(status), N));

    drawnow;
    pause(0.01);   % небольшая задержка для плавности

    % Захват кадра
    frame = getframe(gcf);
    [A, map] = rgb2ind(frame.cdata, 256);   % преобразуем в индексированное изображение

    if first_frame
        imwrite(A, map, gif_filename, 'gif', 'LoopCount', Inf, 'DelayTime', delay_time);
        first_frame = false;
    else
        imwrite(A, map, gif_filename, 'gif', 'WriteMode', 'append', 'DelayTime', delay_time);
    end

    % --- 4. Проверка полного заражения и остановка ---
    if sum(status) == N
        full_infection_occurred = true;
        fprintf('Все особи заражены! Номер итерации: %d\n', iter);
    end
end

%% Вспомогательная функция отражения координаты от границ
function x_ref = reflect(x, L)
    % отражает координаты x, вышедшие за пределы [0, L]
    x_ref = x;
    % ниже нижней границы
    below = x < 0;
    x_ref(below) = -x(below);
    % выше верхней границы
    above = x > L;
    x_ref(above) = 2*L - x(above);
end