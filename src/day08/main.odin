package day08

import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"

main :: proc() {
	data, err := os.read_entire_file_from_path("input/08", context.allocator)
	fmt.assertf(err == nil, "I/O error: %v", err)
	defer delete(data, context.allocator)

	seed: string
	start: int
	length: int

	str := string(data)
	for line in strings.split_lines_iterator(&str) {
		parts := strings.split(line, ": ")

		if parts[0] == "Seed" {
			seed = parts[1]
			continue
		}

		num, ok := strconv.parse_int(parts[1])
		fmt.assertf(ok, "Invalid int: '%v'", parts[1])

		switch parts[0] {
		case "Password start":
			start = num
		case "Password length":
			length = num
		}
	}

	for i := 0; len(seed) < start + length; i += 1 {
		sub, ok := strings.substring(seed, i, i + i + 1)
		fmt.assertf(ok, "Invalid substring")
		seed = strings.concatenate({seed, strings.reverse(sub)})
	}

	password, ok := strings.substring(seed, start - 1, start + length - 1)
	fmt.assertf(ok, "Invalid substring")
	fmt.println("part 1:", password)
}
