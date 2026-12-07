package day07

import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"

Vec2 :: struct {
	x: int,
	y: int,
}

PositionType :: enum {
	Absolute,
	Offset,
	Between,
}

Position :: struct {
	type: PositionType,
	pos:  Vec2,
	a:    string,
	b:    string,
}

vec2_parse :: proc(str: string) -> Vec2 {
	parts, err := strings.split(str, ",")
	fmt.assertf(err == nil, "Split error: %v", err)
	fmt.assertf(len(parts) == 2, "Invalid vec2: '%v'", parts)

	x, ok := strconv.parse_int(parts[0])
	fmt.assertf(ok, "Invalid x: '%v'", parts[0])

	y: int
	y, ok = strconv.parse_int(parts[1])
	fmt.assertf(ok, "Invalid y: '%v'", parts[1])

	return Vec2{x = x, y = y}
}

vec2_add :: proc(v1, v2: Vec2) -> Vec2 {
	return Vec2{x = v1.x + v2.x, y = v1.y + v2.y}
}

vec2_between :: proc(v1, v2: Vec2) -> Vec2 {
	return Vec2{x = v1.x + ((v2.x - v1.x) / 2), y = v1.y + ((v2.y - v1.y) / 2)}
}

position_resolve :: proc(positions: map[string]Position, position: Position) -> Vec2 {
	switch position.type {
	case .Absolute:
		return position.pos
	case .Offset:
		a := position_resolve(positions, positions[position.a])
		return vec2_add(position.pos, a)
	case .Between:
		a := position_resolve(positions, positions[position.a])
		b := position_resolve(positions, positions[position.b])
		return vec2_between(a, b)
	case:
		return Vec2{}
	}
}

main :: proc() {
	data, err := os.read_entire_file_from_path("input/07", context.allocator)
	fmt.assertf(err == nil, "I/O error: %v", err)
	defer delete(data, context.allocator)

	positions := make(map[string]Position)

	str := string(data)
	for line in strings.split_lines_iterator(&str) {
		parts, err := strings.split(line, " ")
		fmt.assertf(err == nil, "Split error: %v", err)

		if parts[2] == "at" {
			vec2 := vec2_parse(parts[3])
			positions[parts[0]] = Position {
				type = .Absolute,
				pos  = vec2,
			}
			continue
		}

		if parts[3] == "from" {
			vec2 := vec2_parse(parts[2])
			positions[parts[0]] = Position {
				type = .Offset,
				pos  = vec2,
				a    = parts[4],
			}
			continue
		}

		if parts[2] == "between" {
			positions[parts[0]] = Position {
				type = .Between,
				a    = parts[3],
				b    = parts[5],
			}
		}
	}

	shovel := positions["SHOVEL"]
	shovel_pos := position_resolve(positions, shovel)
	fmt.printfln("part 1: %v,%v", shovel_pos.x, shovel_pos.y)
}
