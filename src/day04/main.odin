package day04

import "core:fmt"
import "core:os"
import "core:strings"

is_valid :: proc(line: string, length: int) -> bool {
	parts: [dynamic]string
	for i := 0; i < len(line); i += length {
		part, ok := strings.substring(line, i, min(i + length, len(line)))
		fmt.assertf(ok, "Invalid substring")
		append(&parts, part)
	}

	for part, i in parts {
		for cmp in parts[i + 1:] {
			for j := 0; j < min(len(part), len(cmp)); j += 1 {
				if part[j] == '?' || cmp[j] == '?' {
					continue
				}
				if part[j] != cmp[j] {
					return false
				}
			}
		}
	}

	return true
}

main :: proc() {
	data, err := os.read_entire_file_from_path("input/04", context.allocator)
	fmt.assertf(err == nil, "I/O error: %v", err)
	defer delete(data, context.allocator)

	instructions := 0

	str := string(data)
	for line in strings.split_lines_iterator(&str) {
		shortest := 0
		for i := 1; i <= len(line); i += 1 {
			if is_valid(line, i) {
				shortest = i
				break
			}
		}
		fmt.assertf(shortest > 0, "No valid sequence found in '%v'", line)
		instructions += shortest
	}

	fmt.println("part 1:", instructions)

	lines: []string
	lines, err = strings.split_lines(string(data))
	fmt.assertf(err == nil, "Split error: %v", err)

	barcode: string
	barcode, err = strings.join(lines, "")
	fmt.assertf(err == nil, "Join error: %v", err)

	for i := 1; i <= len(barcode); i += 1 {
		if is_valid(barcode, i) {
			fmt.println("part 2:", i)
			break
		}
	}
}
