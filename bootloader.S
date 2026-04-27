.syntax unified @ Єдиний синтаксис ARM/Thumb
.cpu cortex-m4 @ Цільовий процесор Cortex-M4
.thumb @ Використовується Thumb-режим

.global bootload @ Робимо bootloader видимим для інших модулів

.section .rodata @ Секція константних даних
image: .incbin "kernel.bin" @ Вбудовуємо двійковий образ kernel
end_of_image: @ Мітка одразу після kernel.bin
boot_done_msg: .asciz "bootloader finished" @ Повідомлення про завершення копіювання

.section .text @ Секція виконуваного коду
bootload: @ Початок коду bootloader
ldr r5, =image @ r5 = адреса початку вбудованого образу
ldr r6, =end_of_image @ r6 = адреса кінця вбудованого образу
ldr r7, =_ram_start @ r7 = початкова адреса RAM для завантаження kernel

copy_loop: @ Цикл копіювання для варіанту 0
cmp r5, r6 @ Перевіряємо, чи не дійшли до кінця образу
bhs copy_done @ Якщо так, завершуємо копіювання
ldr r4, [r5], #4 @ Читаємо слово з інкрементом адреси джерела
str r4, [r7], #4 @ Записуємо слово з інкрементом адреси призначення
b copy_loop @ Повторюємо копіювання

copy_done: @ Мітка завершення копіювання
ldr r0, =boot_done_msg @ Завантажуємо адресу повідомлення
bl dbgput_line @ Виводимо повідомлення в консоль

ldr r1, =_ram_start @ r1 = база завантаженого kernel у RAM
ldr r0, [r1] @ Зчитуємо початкове значення MSP із таблиці векторів kernel
msr msp, r0 @ Перемикаємо стек на стек kernel

ldr r0, =0xE000ED08 @ Адреса регістра SCB->VTOR
ldr r2, =_ram_start @ Нова база таблиці векторів
str r2, [r0] @ Перенаправляємо VTOR на таблицю векторів kernel
dsb @ Завершуємо всі операції запису перед переходом
isb @ Оновлюємо конвеєр команд перед переходом

ldr lr, =bootload_end @ Готуємо резервну адресу повернення
add lr, lr, #1 @ Додаємо Thumb-біт до LR

ldr r0, [r1, #4] @ Зчитуємо адресу RESET-обробника kernel
bx r0 @ Передаємо керування завантаженій програмі

bootload_end: @ Мітка на випадок повернення з kernel
b bootload_end @ Якщо kernel повернувся, зациклюємося
