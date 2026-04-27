.syntax unified @ Єдиний синтаксис ARM/Thumb
.cpu cortex-m4 @ Цільовий процесор Cortex-M4
.thumb @ Використовується Thumb-режим

.global vtable @ Робимо таблицю векторів глобальною
.global __hard_reset__ @ Робимо RESET-обробник глобальним

.type vtable, %object @ Тип символу як об'єкт
.type __hard_reset__, %function @ Тип символу як функцію

.section .interrupt_vector @ Секція таблиці векторів
vtable: @ Початок таблиці векторів
.word __stack_start @ Початкове значення стекового покажчика
.word __hard_reset__ + 1 @ Адреса RESET-обробника з Thumb-бітом
.size vtable, .-vtable @ Розмір таблиці векторів

.section .rodata @ Секція константних даних
boot_msg: .asciz "bootloader started" @ Повідомлення про старт bootloader

.section .text @ Секція виконуваного коду
__hard_reset__: @ Точка входу після RESET
ldr r0, =__stack_start @ Завантажуємо адресу вершини стека
mov sp, r0 @ Ініціалізуємо стек

ldr r0, =boot_msg @ Завантажуємо адресу стартового повідомлення
bl dbgput_line @ Виводимо повідомлення в консоль

bl bootload @ Передаємо керування завантажувачу

halt: @ Мітка нескінченного циклу
b halt @ Якщо керування повернулося, залишаємося тут
.size __hard_reset__, .-__hard_reset__ @ Розмір RESET-обробника
