const std = @import("std");

// Extern declarations для C-функций (без @cImport и headers)
extern fn terminal_setcolor(color: u8) void;
extern fn terminal_writestring(str_ptr: [*c]const u8) void;

// Экспорт для C
export fn zig_print_colored(fg: u8, bg: u8, str_ptr: [*c]const u8) void {
    const color: u8 = fg | (bg << 4);
    terminal_setcolor(color);
    terminal_writestring(str_ptr);
}
