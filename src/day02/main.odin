package main

import "core:fmt"
import "core:os"
import "core:slice"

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

color_previous :: proc(color: Color) -> Color {
	target := int(color) - 1
	for target < 0 {
		target += len(Color)
	}
	return Color(target)
}

color_next :: proc(color: Color) -> Color {
	return Color((int(color) + 1) % len(Color))
}

color_distance :: proc(from, to: Color) -> int {
	distance := 1
	current := color_next(from)
	for current != to {
		current = color_next(current)
		distance += 1
	}
	return distance
}

main :: proc() {
	data, err := os.read_entire_file_from_path("input/02", context.allocator)
	fmt.assertf(err == nil, "I/O error: %v", err)
	defer delete(data, context.allocator)

	program: [dynamic]Color
	for chr in string(data) {
		color, ok := color_parse(chr)
		fmt.assertf(ok, "Unknown color: %v", chr)

		append(&program, color)
	}

	current := Color.Red
	steps := 0

	for color in program {
		current = color_next(current)
		steps += 1

		for current != color {
			current = color_next(current)
			steps += 1
		}
	}

	fmt.println("part 1:", steps)

	current = Color.Red
	steps = 0

	for len(program) > 0 {
		target := current
		for {
			index, found := slice.linear_search(program[:], target)
			if !found {
				target = color_previous(target)
				continue
			}
			unordered_remove(&program, index)
			break
		}
		steps += color_distance(current, target)
		current = target
	}

	fmt.println("part 2:", steps)
}
