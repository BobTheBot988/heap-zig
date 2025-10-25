//! By convention, root.zig is the root source file when making a library.
const std = @import("std");

pub fn Heap(T: anytype) type {
    // This is the actual Heap type
    return struct {
        const Self = @This(); // The type of this struct

        // The heap's data is stored in an ArrayList
        items: std.ArrayList(T),

        /// Initialize a new, empty heap.
        pub fn init() Self {
            return Self;
        }

        /// Free the heap's memory.
        pub fn deinit(self: *Self) void {
            self.items.deinit();
        }

        /// Add an item to the heap, maintaining the heap property.
        pub fn push(self: *Self, item: T) !void {
            try self.items.append(item);
            self.siftUp(self.items.items.len - 1);
        }

        /// Remove and return the smallest item (root) from the heap.
        /// Returns `null` if the heap is empty.
        pub fn pop(self: *Self) ?T {
            if (self.items.items.len == 0) return null;

            // Swap the root (smallest) with the last element
            const last_index = self.items.items.len - 1;
            self.items.swap(0, last_index);

            // Pop the last element (which was the root)
            const popped_val = self.items.pop();

            // Sift the new root down to its correct position
            if (self.items.items.len > 0) {
                self.siftDown(0);
            }

            return popped_val;
        }

        /// View the smallest item without removing it.
        pub fn peek(self: *const Self) ?T {
            if (self.items.items.len == 0) return null;
            return self.items.items[0];
        }

        /// Returns the number of items in the heap.
        pub fn length(self: *const Self) usize {
            return self.items.items.len;
        }

        // --- Internal Helper Functions ---

        /// Move an item up the heap to its correct position.
        fn siftUp(self: *Self, index: usize) void {
            var i = index;
            while (i > 0) {
                const parent_i = (i - 1) / 2;

                // If item is smaller than its parent, swap them
                if (self.items.items[i] < self.items.items[parent_i]) {
                    self.items.swap(i, parent_i);
                    i = parent_i;
                } else {
                    // Item is in the correct position
                    break;
                }
            }
        }
        fn getMemoryUsage(self: *Self) void {
            // Get the type T from the heap instance
            const ty = self.items.T;

            // This is the total memory reserved on the heap for the items
            const allocated_bytes = self.items.capacity * @sizeOf(ty);
            std.debug.print("Memory allocated for items: {} bytes\n", .{allocated_bytes});

            // If you only want to know the bytes *currently in use* (not total reserved):
            const used_bytes = self.items.items.len * @sizeOf(ty);
            std.debug.print("Memory in use by items: {} bytes\n", .{used_bytes});

            const total_memory = @sizeOf(self) + (self.items.capacity * @sizeOf(ty));
            std.debug.print("Total memory footprint: {} bytes\n", .{total_memory});
        }

        /// Move an item down the heap to its correct position.
        fn siftDown(self: *Self, index: usize) void {
            var i = index;
            const len = self.items.items.len;

            while (true) {
                const left_i = (i << 1) + 1;
                const right_i = left_i + 1;
                var smallest_i = i; // Assume current node is smallest

                // Check if left child exists and is smaller
                if (left_i < len and self.items.items[left_i] < self.items.items[smallest_i]) {
                    smallest_i = left_i;
                }

                // Check if right child exists and is smaller
                if (right_i < len and self.items.items[right_i] < self.items.items[smallest_i]) {
                    smallest_i = right_i;
                }

                // If the smallest is not the current node, swap and continue
                if (smallest_i != i) {
                    self.items.swap(i, smallest_i);
                    i = smallest_i;
                } else {
                    // Item is in the correct position
                    break;
                }
            }
        }
    };
}

pub fn add(a: i32, b: i32) i32 {
    return a + b;
}
test "int heap 1k items" {
    const gpa = std.testing.allocator;
    defer _ = gpa.deinit();

    // Create an integer min-heap
    const IntHeap = Heap(i32);
    var heap = IntHeap.init();
    defer heap.deinit();

    // This would fail to compile:
    // const StringHeap = Heap([]const u8);
    for (0..1000) |value| {
        try heap.push(@as(i32, value));
    }
    heap.getMemoryUsage();
    // --- Assert the heap works ---
    try std.testing.expectEqual(heap.length(), 1000);
    for (0..1000) |i| {
        const popped = heap.pop().?;
        try std.testing.expectEqual(@as(i32, @intCast(i)), popped);
    }
    try std.testing.expectEqual(heap.length(), 0);
    try std.testing.expect(heap.pop() == null);
}
test "float Heap 1k items" {
    const gpa = std.testing.allocator;
    defer _ = gpa.deinit();

    var FloatHeap = Heap(f32);
    var heap = FloatHeap.init();
    defer heap.deinit();
    const r = std.Random.DefaultPrng.init();
    const rand: std.random = r.random();
    for (0..1000) |_| {
        try heap.push(rand.floatNorm(f32));
    }
    heap.getMemoryUsage();
    // --- Assert the heap works ---
    try std.testing.expectEqual(heap.length(), 1000);
    var last_val: f32 = -std.math.inf(f32);
    while (heap.pop()) |popped| {
        try std.testing.expect(popped >= last_val);
        last_val = popped;
    }
    try std.testing.expectEqual(heap.length(), 0);
}
test "basic add functionality" {
    try std.testing.expect(add(3, 7) == 10);
}
