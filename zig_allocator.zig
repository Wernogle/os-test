const std = @import("std");

// Extern declarations для C-функций (top-level!)
extern fn terminal_writestring(str_ptr: [*c]const u8) void;

// Глобальный bump-allocator (простой: текущий указатель + размер)
var allocator_ptr: usize = 0x100000;  // Начало heap'а (после kernel'а)
var allocator_end: usize = 0x200000;  // Конец (1MB)

export fn zig_allocator_init() void {
    allocator_ptr = 0x100000;
}

export fn zig_alloc(size: usize) ?[*]u8 {
    if (allocator_ptr + size > allocator_end) {
        return null;  // Out of memory
    }
    const ptr: [*]u8 = @ptrFromInt(allocator_ptr);
    allocator_ptr += size;
    // Обнуляем память (простой цикл вместо @memset для freestanding)
    var i: usize = 0;
    while (i < size) : (i += 1) {
        ptr[i] = 0;
    }
    return ptr;
}

export fn zig_print_from_alloc(size: usize, ptr: [*]u8) void {
    _ = size;  // Suppress unused param warning
    // Выводим из аллоцированного буфера (используем C-терминал)
    const str: [*:0]const u8 = @ptrCast(ptr);
    terminal_writestring(str);
    // zig_free(ptr, size);  // Закомментировал: bump-allocator не free'ит (для простоты)
}

fn zig_free(ptr: [*]u8, size: usize) void {
    // Bump не free'ит, но для демо: сдвинем назад (не thread-safe!)
    allocator_ptr = @intFromPtr(ptr) - size;
}
