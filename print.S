.syntax unified @ Єдиний синтаксис ARM/Thumb
.cpu cortex-m4 @ Цільовий процесор Cortex-M4
.thumb @ Використовується Thumb-режим

#define SEMIHOSTING_SYS_WRITE0 #0x04 @ Код операції semihosting для виведення рядка
#define SEMIHOSTING #0xAB @ Код виклику BKPT для semihosting

.section .data @ Секція змінних даних
str_hex: .asciz "0xXXXXXXXX
" @ Буфер для виведення числа у hex
_newline_sym: .asciz "
" @ Символи переходу на новий рядок

.section .text @ Секція виконуваного коду
.global dbgput @ Робимо функцію виведення рядка глобальною
.global dbgput_line @ Робимо функцію виведення рядка з переходом глобальною
.global newline @ Робимо функцію переходу на новий рядок глобальною
.global dbgput_num @ Робимо функцію виведення числа глобальною

dbgput: @ Виведення рядка без переходу на новий рядок
push {lr} @ Зберігаємо адресу повернення
mov r1, r0 @ r1 = адреса рядка
mov r0, SEMIHOSTING_SYS_WRITE0 @ r0 = код операції semihosting
bkpt SEMIHOSTING @ Викликаємо semihosting
pop {pc} @ Повертаємося з функції

dbgput_line: @ Виведення рядка з переходом на новий рядок
push {lr} @ Зберігаємо адресу повернення
mov r1, r0 @ r1 = адреса основного рядка
mov r0, SEMIHOSTING_SYS_WRITE0 @ r0 = код операції semihosting
bkpt SEMIHOSTING @ Виводимо основний рядок
ldr r1, =_newline_sym @ r1 = адреса символів нового рядка
mov r0, SEMIHOSTING_SYS_WRITE0 @ r0 = код операції semihosting
bkpt SEMIHOSTING @ Виводимо новий рядок
pop {pc} @ Повертаємося з функції

newline: @ Окремий вивід нового рядка
push {lr} @ Зберігаємо адресу повернення
ldr r1, =_newline_sym @ r1 = адреса символів нового рядка
mov r0, SEMIHOSTING_SYS_WRITE0 @ r0 = код операції semihosting
bkpt SEMIHOSTING @ Виводимо новий рядок
pop {pc} @ Повертаємося з функції

dbgput_num: @ Виведення числа у форматі 0xXXXXXXXX
push {lr} @ Зберігаємо адресу повернення
mov r2, #9 @ r2 = індекс останньої hex-цифри
mov r3, #0x0F @ r3 = маска для виділення тетради
ldr r1, =str_hex @ r1 = адреса буфера

next_digit: @ Початок циклу побудови рядка
push {r0} @ Зберігаємо поточне значення числа
and r0, r3 @ Виділяємо молодшу тетраду
add r0, #48 @ Перетворюємо 0..9 у ASCII
cmp r0, #58 @ Перевіряємо межу між цифрами і літерами
blo store_digit @ Якщо це цифра, одразу записуємо
add r0, #7 @ Коригуємо код для A..F

store_digit: @ Запис однієї hex-цифри у буфер
strb r0, [r1, r2] @ Записуємо символ у буфер
pop {r0} @ Повертаємо початкове число
lsr r0, r0, #4 @ Зсуваємо число на одну тетраду вправо
sub r2, #1 @ Переходимо до попередньої позиції
cmp r2, #2 @ Перевіряємо, чи всі цифри вже заповнені
bge next_digit @ Якщо ні, повторюємо цикл

ldr r1, =str_hex @ r1 = адреса готового буфера
mov r0, SEMIHOSTING_SYS_WRITE0 @ r0 = код операції semihosting
bkpt SEMIHOSTING @ Виводимо сформований рядок
pop {pc} @ Повертаємося з функції
