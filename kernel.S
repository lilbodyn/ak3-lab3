.syntax unified @ Єдиний синтаксис ARM/Thumb
.cpu cortex-m4 @ Цільовий процесор Cortex-M4
.thumb @ Використовується Thumb-режим

.global vtable_kernel @ Робимо таблицю векторів kernel глобальною
.global __kernel_reset__ @ Робимо RESET-обробник kernel глобальним

.type vtable_kernel, %object @ Тип символу як об'єкт
.type __kernel_reset__, %function @ Тип символу як функцію

.section .interrupt_vector @ Секція таблиці векторів kernel
vtable_kernel: @ Початок таблиці векторів kernel
.word __stack_start @ Початкове значення стекового покажчика kernel
.word __kernel_reset__ + 1 @ Адреса RESET-обробника kernel з Thumb-бітом
.size vtable_kernel, .-vtable_kernel @ Розмір таблиці векторів kernel

.section .rodata @ Секція константних рядків
kernel_msg: .asciz "kernel started" @ Повідомлення про старт kernel
result_msg: .asciz "result in r0: " @ Підпис перед результатом

.section .text @ Секція виконуваного коду
__kernel_reset__: @ Точка входу kernel після RESET
ldr r0, =__stack_start @ Завантажуємо адресу вершини стека kernel
mov sp, r0 @ Ініціалізуємо стек kernel

ldr r0, =kernel_msg @ Завантажуємо адресу стартового повідомлення
bl dbgput_line @ Виводимо повідомлення в консоль

mov r0, #7 @ r0 = a
mov r1, #4 @ r1 = b
mov r2, #5 @ r2 = c

sub r3, r0, r1 @ r3 = a - b
lsl r4, r3, #1 @ r4 = 2 * (a - b)
add r3, r4, r3 @ r3 = 3 * (a - b)

mov r5, #1 @ r5 = 1
lsl r5, r5, r2 @ r5 = 2^c

add r0, r3, r5 @ r0 = (a - b) * 3 + 2^c

push {r0} @ Тимчасово зберігаємо результат
ldr r0, =result_msg @ Завантажуємо адресу текстового підпису
bl dbgput @ Виводимо підпис без переходу на новий рядок
pop {r0} @ Повертаємо результат у r0
bl dbgput_num @ Виводимо результат у шістнадцятковому форматі

kernel_end: @ Кінцева мітка kernel
b kernel_end @ Після завершення роботи залишаємося у циклі
.size __kernel_reset__, .-__kernel_reset__ @ Розмір RESET-обробника kernel
