package main

import "core:fmt"
import "core:os"

Color :: enum {
	Red,
	Orange,
	Yellow,
	Green,
	Blue,
	Violet,
}

color_parse :: proc(char: rune) -> (color: Color, ok: bool) {
	switch char {
	case 'r':
		return .Red, true
	case 'o':
		return .Orange, true
	case 'y':
		return .Yellow, true
	case 'g':
		return .Green, true
	case 'b':
		return .Blue, true
	case 'v':
		return .Violet, true
	case:
		return .Red, false
	}
}

color_next :: proc(color: Color) -> Color {
	return Color((int(color) + 1) % len(Color))
}

main :: proc() {
	data, err := os.read_entire_file_from_path("input/02", context.allocator)
	fmt.assertf(err == nil, "I/O error: %v", err)
	defer delete(data, context.allocator)

	current := Color.Red
	steps := 0

	for chr in string(data) {
		color, ok := color_parse(chr)
		fmt.assertf(ok, "Unknown color: %v", chr)

		current = color_next(current)
		steps += 1

		for current != color {
			current = color_next(current)
			steps += 1
		}
	}

	fmt.println("part 1:", steps)
}
