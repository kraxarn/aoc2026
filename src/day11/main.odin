package day11

import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"

parse_int :: proc(str: string) -> int {
	value, ok := strconv.parse_int(str)
	fmt.assertf(ok, "Invalid int: '%v'", str)
	return value
}

main :: proc() {
	data, err := os.read_entire_file_from_path("input/11", context.allocator)
	fmt.assertf(err == nil, "I/O error: %v", err)
	defer delete(data, context.allocator)

	acc := 2026

	str := string(data)
	for line in strings.split_lines_iterator(&str) {
		parts := strings.split(line, " ")

		if len(parts) == 9 {
			cmp := parts[7]
			value := parse_int(parts[8])
			if cmp == "<" && acc >= value {
				continue
			}
			if cmp == ">" && acc <= value {
				continue
			}
		}

		if parts[3] == "+" {
			acc = acc + parse_int(parts[4])
		} else if parts[3] == "-" {
			acc = parse_int(parts[2]) - acc
		}
	}

	fmt.println("part 1:", acc)
}
