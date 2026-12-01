package main

import "core:fmt"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"

Value :: struct {
	id:  int,
	num: int,
}

main :: proc() {
	data, err := os.read_entire_file_from_path("input/01", context.allocator)
	fmt.assertf(err == nil, "I/O error: %v", err)
	defer delete(data, context.allocator)

	values := make(map[int]int)
	defer delete(values)

	str := string(data)
	for line in strings.split_lines_iterator(&str) {
		value, ok := strconv.parse_int(line)
		fmt.assertf(ok, "Invalid line: %v", line)
		values[value] = values[value] + 1
	}

	sorted: [dynamic]Value
	for id, num in values {
		append(&sorted, Value{id = id, num = num})
	}

	max_num :: proc(i, j: Value) -> bool {
		return i.num > j.num
	}
	slice.sort_by(sorted[:], max_num)

	mul :: proc(v: int, u: Value) -> int {
		return v * u.id
	}
	fmt.println("part 1:", slice.reduce(sorted[:3], 1, mul))

	min_num :: proc(i, j: Value) -> bool {
		return i.num < j.num
	}
	slice.sort_by(sorted[:], min_num)

	fmt.println("part 2:", slice.reduce(sorted[:3], 1, mul))
}
